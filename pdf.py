"""Génération des PDF (devis, facture, avoir) avec ReportLab — ENF-01 à ENF-07.
A4 portrait, marges 18 mm, polices TrueType EMBARQUÉES (Bitstream Vera livrée avec ReportLab), noir et blanc lisible,
en-tête de tableau répété, « Page x/y », cachet + signature sur la DERNIÈRE page uniquement, mention pédagogique partout."""
import io, os
from datetime import date, datetime
from reportlab.lib import colors
from reportlab.lib.enums import TA_RIGHT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas as rl_canvas
from reportlab.platypus import (BaseDocTemplate, Frame, Image, KeepTogether, PageTemplate, Paragraph, Spacer, Table,
                                TableStyle, Flowable)
import reportlab
import calcul as C

MENTION = "Document généré dans le cadre d'un projet pédagogique ENSPY – sans valeur commerciale ni fiscale"
_FD = os.path.join(os.path.dirname(reportlab.__file__), "fonts")
for nom, f in (("AF", "Vera.ttf"), ("AF-B", "VeraBd.ttf"), ("AF-I", "VeraIt.ttf"), ("AF-BI", "VeraBI.ttf")):
    pdfmetrics.registerFont(TTFont(nom, os.path.join(_FD, f)))
pdfmetrics.registerFontFamily("AF", normal="AF", bold="AF-B", italic="AF-I", boldItalic="AF-BI")

TITRES = {"DEVIS": "DEVIS", "FACTURE": "FACTURE", "AVOIR": "FACTURE D'AVOIR"}
S = ParagraphStyle("n", fontName="AF", fontSize=8.5, leading=11)
SB = ParagraphStyle("b", parent=S, fontName="AF-B")
SR = ParagraphStyle("r", parent=S, alignment=TA_RIGHT)
SP = ParagraphStyle("p", parent=S, fontSize=7.5, leading=9.5)


def _d(x):
    """Date -> JJ/MM/AAAA (retour R4)."""
    if x is None or x == "":
        return "—"
    if isinstance(x, (date, datetime)):
        return x.strftime("%d/%m/%Y")
    a, m, j = str(x)[:10].split("-")
    return f"{j}/{m}/{a}"


def _n(v):
    """Montant avec séparateur de milliers (espace simple, sûr dans le PDF)."""
    return C.formater(int(v)).replace("\u00a0", " ").replace("\u202f", " ")


def _q(v):
    """Quantité : entier si possible, sinon virgule décimale."""
    s = f"{float(v):.2f}".rstrip("0").rstrip(".")
    return s.replace(".", ",")


def _esc(t):
    return (str(t or "")).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


class _Cachet(Flowable):
    """Cachet : image stockée en base si elle existe, sinon cachet « SPÉCIMEN » dessiné (retour R4)."""
    def __init__(self, ent, nom_sign, qualite):
        super().__init__(); self.ent, self.nom, self.qualite = ent, nom_sign, qualite
        self.width, self.height = 80 * mm, 34 * mm

    def draw(self):
        c = self.canv
        c.setFont("AF-B", 8); c.drawString(0, self.height - 8, "CACHET + SIGNATURE")
        if self.ent.get("cachet"):
            c.drawImage(__import__("reportlab.lib.utils", fromlist=["ImageReader"]).ImageReader(io.BytesIO(bytes(self.ent["cachet"]))),
                        0, 2, width=26 * mm, height=26 * mm, mask="auto", preserveAspectRatio=True)
        else:
            c.setStrokeColor(colors.black); c.setLineWidth(1.2); c.circle(13 * mm, 14 * mm, 12 * mm)
            c.setFont("AF-B", 7.5); c.drawCentredString(13 * mm, 15 * mm, "SPÉCIMEN"); c.setFont("AF", 5.5)
            c.drawCentredString(13 * mm, 10 * mm, (self.ent.get("sigle") or "")[:14])
        if self.ent.get("signature"):
            c.drawImage(__import__("reportlab.lib.utils", fromlist=["ImageReader"]).ImageReader(io.BytesIO(bytes(self.ent["signature"]))),
                        30 * mm, 4, width=40 * mm, height=22 * mm, mask="auto", preserveAspectRatio=True)
        c.setFont("AF", 7.5)
        c.drawString(30 * mm, 0, f"{self.nom or ''}{' — ' + self.qualite if self.qualite else ''}"[:48])


class _Num(rl_canvas.Canvas):
    """Deux passes pour « Page x/y » et la mention pédagogique en pied de chaque page."""
    def __init__(self, *a, **k):
        super().__init__(*a, **k); self._pages = []

    def showPage(self):
        self._pages.append(dict(self.__dict__)); self._startPage()

    def save(self):
        n = len(self._pages)
        for p in self._pages:
            self.__dict__.update(p)
            self.setFont("AF", 7); self.setFillColor(colors.black)
            self.drawString(18 * mm, 10 * mm, MENTION)
            self.drawRightString(A4[0] - 18 * mm, 10 * mm, f"Page {self._pageNumber}/{n}")
            super().showPage()
        super().save()


def generer_pdf(doc, ent):
    """doc : sortie de db.lire_document ; ent : db.lire_entreprise(avec_images=True). Renvoie les octets du PDF."""
    buf = io.BytesIO()
    cadre = Frame(18 * mm, 16 * mm, A4[0] - 36 * mm, A4[1] - 32 * mm, id="f", leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)
    d = BaseDocTemplate(buf, pagesize=A4, leftMargin=18 * mm, rightMargin=18 * mm, topMargin=16 * mm, bottomMargin=16 * mm,
                        title=f"{TITRES[doc['type_document']]} {doc['numero'] or '(brouillon)'}", author=ent["raison_sociale"])
    d.addPageTemplates([PageTemplate(id="p", frames=[cadre])])
    t = doc["type_document"]; tot = doc["totaux"]
    el = []

    # ---- en-tête (ENF-02) : logo, identité, bloc document
    logo = Spacer(1, 1)
    if ent.get("logo"):
        logo = Image(io.BytesIO(bytes(ent["logo"])), width=24 * mm, height=22 * mm, kind="proportional"); logo.hAlign = "LEFT"
    ident = [Paragraph(f"<b>{_esc(ent['raison_sociale'])}</b> — {_esc(ent['forme_juridique'])} au capital de {_n(ent['capital']).replace(' ', chr(160))} FCFA", S),
             Paragraph(f"{_esc(ent['quartier'])}, {_esc(ent['ville'])}{' · ' + _esc(ent['boite_postale']) if ent.get('boite_postale') else ''}", S),
             Paragraph(f"Tél. {_esc(ent['telephone'])} · {_esc(ent['email'])}", S),
             Paragraph(f"NIU : {_esc(ent['niu'])} · RCCM : {_esc(ent['rccm'])}", S)]
    num = doc["numero"] or "BROUILLON (non numéroté)"
    bloc = [Paragraph(f"<b>{TITRES[t]}</b>", ParagraphStyle("t", parent=SR, fontName="AF-B", fontSize=15, leading=20)), Paragraph(f"<b>N° {_esc(num)}</b>", SR),
            Paragraph(f"Date d'émission : {_d(doc['date_emission']) if doc['date_emission'] else _d(doc['date_creation'])}", SR)]
    if t == "DEVIS":
        if doc["date_emission"]:
            from datetime import timedelta
            de = doc["date_emission"] if isinstance(doc["date_emission"], date) else datetime.strptime(str(doc["date_emission"])[:10], "%Y-%m-%d").date()
            bloc.append(Paragraph(f"Valable jusqu'au : {_d(de + timedelta(days=int(doc['duree_validite_jours'])))}", SR))
        else:
            bloc.append(Paragraph(f"Validité : {doc['duree_validite_jours']} jours à compter de l'émission", SR))
    elif t == "FACTURE":
        bloc.append(Paragraph(f"Échéance : {_d(doc.get('date_echeance'))}", SR))
        if doc.get("numero_devis"):
            bloc.append(Paragraph(f"Réf. devis d'origine : {_esc(doc['numero_devis'])}", SR))
    else:
        bloc.append(Paragraph(f"Avoir sur la facture : {_esc(doc['numero_facture'])}", SR))
        bloc.append(Paragraph(f"Motif : {_esc(doc['motif_avoir'])}", SR))
    ent_t = Table([[logo, ident, bloc]], colWidths=[26 * mm, 88 * mm, 60 * mm])
    ent_t.setStyle(TableStyle([("VALIGN", (0, 0), (-1, -1), "TOP"), ("LEFTPADDING", (0, 0), (-1, -1), 0), ("RIGHTPADDING", (0, 0), (-1, -1), 2)]))
    el += [ent_t, Spacer(1, 4 * mm)]

    # ---- client et lieu d'exécution (ENF-03)
    adr = ", ".join(x for x in [doc.get("f_rue"), doc.get("f_quartier"), doc.get("f_ville"), doc.get("f_bp")] if x)
    cli = [Paragraph("<b>Facturer à :</b>", S), Paragraph(f"<b>{_esc(doc['nom_client'])}</b> (code {_esc(doc['code_client'])})", S),
           Paragraph(_esc(adr), S)]
    if doc["type_client"] == "PM" and doc.get("niu_client"):
        cli.append(Paragraph(f"NIU : {_esc(doc['niu_client'])}", S))
    lieu = [Paragraph("<b>Lieu d'exécution :</b>", S)]
    lieu.append(Paragraph(_esc(", ".join(x for x in [doc.get("e_rue"), doc.get("e_quartier"), doc.get("e_ville")] if x) or "—"), S))
    bt = Table([[cli, lieu]], colWidths=[100 * mm, 74 * mm])
    bt.setStyle(TableStyle([("BOX", (0, 0), (0, 0), 0.6, colors.black), ("BOX", (1, 0), (1, 0), 0.6, colors.black),
                            ("VALIGN", (0, 0), (-1, -1), "TOP"), ("LEFTPADDING", (0, 0), (-1, -1), 4), ("TOPPADDING", (0, 0), (-1, -1), 3)]))
    el += [bt, Spacer(1, 4 * mm)]

    # ---- tableau (ENF-04, ENF-06 : en-tête répété) ; sections avec sous-totaux, main-d'œuvre distincte
    rows = [["N°", "Désignation", "Unité", "Qté", "P.U. HT", "Montant HT"]]
    styles = [("FONT", (0, 0), (-1, 0), "AF-B", 8), ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#DDDDDD")),
              ("FONT", (0, 1), (-1, -1), "AF", 8.5), ("ALIGN", (3, 0), (-1, -1), "RIGHT"), ("ALIGN", (0, 0), (0, -1), "CENTER"),
              ("LINEBELOW", (0, 0), (-1, -1), 0.25, colors.grey), ("BOX", (0, 0), (-1, -1), 0.6, colors.black),
              ("VALIGN", (0, 0), (-1, -1), "MIDDLE")]
    cur_s, sous = None, 0
    def fin_section(i_row, titre):
        rows.append(["", Paragraph(f"<b>Sous-total {_esc(titre)}</b>", SR), "", "", "", _n(sous)])
        styles.append(("FONT", (5, len(rows) - 1), (5, len(rows) - 1), "AF-B", 8.5))
        styles.append(("SPAN", (0, len(rows) - 1), (4, len(rows) - 1)))
    titre_prec = None
    for l in doc["lignes"]:
        if l["num_section"] != cur_s:
            if cur_s is not None:
                fin_section(None, titre_prec)
            cur_s, sous, titre_prec = l["num_section"], 0, l["titre_section"]
            rows.append([Paragraph(f"<b>{_esc(l['titre_section'])}</b>", S), "", "", "", "", ""])
            styles += [("SPAN", (0, len(rows) - 1), (5, len(rows) - 1)), ("BACKGROUND", (0, len(rows) - 1), (-1, len(rows) - 1), colors.HexColor("#EEEEEE"))]
        if l["num_ligne"] is None:
            continue
        if l["quantite"] is not None:
            qte = _q(l["quantite"])
        else:
            qte = f"{_q(l['nb_jours'])}×{int(l['nb_personnes'])}"
        sous += int(l["montant"])
        rows.append([str(l["num_ligne"]), Paragraph(_esc(l["libelle_ligne"]), S), l["code_unite"] or "", qte,
                     _n(l["pu_applique_ht"]), _n(l["montant"])])
    if cur_s is not None:
        fin_section(None, titre_prec)
    tab = Table(rows, colWidths=[10 * mm, 72 * mm, 14 * mm, 20 * mm, 28 * mm, 30 * mm], repeatRows=1)
    tab.setStyle(TableStyle(styles))
    el += [tab, Spacer(1, 4 * mm)]

    # ---- pied (ENF-05)
    lettres = C.montant_en_lettres(tot["total_ttc"])
    remise_lib = f"Remise ({_q(doc['taux_remise'])} %)" if doc.get("taux_remise") is not None else "Remise"
    tva_lib = f"TVA {_q(doc['taux'])} %" + (" (exonéré)" if doc["exonere"] else "")
    tt = Table([["Total HT brut", _n(tot["total_ht_brut"])], [remise_lib, "− " + _n(tot["remise"])], ["Net HT", _n(tot["net_ht"])],
                [tva_lib, _n(tot["tva"])], ["TOTAL TTC (FCFA)", _n(tot["total_ttc"])]], colWidths=[40 * mm, 34 * mm])
    tt.setStyle(TableStyle([("FONT", (0, 0), (-1, -1), "AF", 8.5), ("FONT", (0, -1), (-1, -1), "AF-B", 10), ("ALIGN", (1, 0), (1, -1), "RIGHT"),
                            ("BOX", (0, 0), (-1, -1), 0.6, colors.black), ("LINEABOVE", (0, -1), (-1, -1), 1, colors.black)]))
    cond = []
    if doc["exonere"]:
        cond.append(Paragraph(f"<b>TVA non applicable :</b> {_esc(doc.get('motif_exoneration'))}", S))
    arrete = Paragraph(f"Arrêté {'le présent devis' if t == 'DEVIS' else 'la présente ' + ('facture' if t == 'FACTURE' else 'facture d’avoir')} à la somme de : <b>{_esc(lettres)}</b>.", S)
    bas = Table([[[arrete, Spacer(1, 2 * mm)] + cond, tt]], colWidths=[100 * mm, 74 * mm])
    bas.setStyle(TableStyle([("VALIGN", (0, 0), (-1, -1), "TOP"), ("LEFTPADDING", (0, 0), (-1, -1), 0)]))
    el.append(KeepTogether([bas, Spacer(1, 3 * mm)]))
    infos = [Paragraph(f"<b>Conditions :</b> {_esc(ent['conditions_generales'])}", SP),
             Paragraph(f"<b>Coordonnées bancaires :</b> {_esc(ent['banque'])} — RIB {_esc(ent['rib'])}"
                       f"{' · Mobile Money : ' + _esc(ent['compte_mobile_money']) if ent.get('compte_mobile_money') else ''}", SP)]
    # cachet + signature : bloc final indivisible => uniquement sur la DERNIÈRE page (ENF-06)
    el.append(KeepTogether(infos + [Spacer(1, 4 * mm), _Cachet(ent, ent.get("nom_signataire"), ent.get("qualite_signataire"))]))
    d.build(el, canvasmaker=_Num)
    return buf.getvalue()
