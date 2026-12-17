"""
app/pdf_documents.py : génération des PDF (devis, facture, avoir) au format Aurevia Solutions.

Dépendance :  pip install reportlab
Images (logo, cachet, signature) : les colonnes entreprise.logo / cachet / signature contiennent
un chemin de fichier. Il est cherché dans le dossier de la variable d'environnement
AUREVIA_ASSETS (par défaut : le dossier courant). Une image introuvable est simplement ignorée.
"""
import io
import os
from datetime import date, datetime, timedelta
from decimal import Decimal, ROUND_HALF_UP
from xml.sax.saxutils import escape

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_RIGHT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import mm
from reportlab.lib.utils import ImageReader
from reportlab.platypus import Image, Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle

DOSSIER_IMAGES = os.getenv("AUREVIA_ASSETS", ".")
MENTION_FICTIF = " (fictif)"  # mets "" quand ce ne sera plus un projet pédagogique
NOTE_PEDAGOGIQUE = "Document généré dans le cadre d'un projet pédagogique ENSPY sans valeur commerciale ni fiscale"

GRIS = colors.HexColor("#e6e9ee")
BEIGE = colors.HexColor("#f4ebe3")
TRAIT = colors.HexColor("#333333")


# ======================================================================
#  Outils de calcul et de formatage (réutilisés par l'API)
# ======================================================================
def nb(x) -> str:
    """1234567 -> '1 234 567' ; 19.25 -> '19,25' (espaces ordinaires)."""
    x = Decimal(str(x))
    if x == x.to_integral_value():
        return f"{int(x):,}".replace(",", " ")
    return f"{x:,.2f}".replace(",", " ").replace(".", ",").rstrip("0").rstrip(",")


def _dec(v, defaut="1") -> Decimal:
    return Decimal(str(v if v is not None else defaut))


def est_ligne_jours(l: dict) -> bool:
    """Même règle que la vue v_totaux_document."""
    return l.get("nature_article") == "Service" and (l.get("nb_jours") is not None or l.get("nb_personnes") is not None)


def montant_ligne(l: dict) -> Decimal:
    q, pu = _dec(l["quantite"]), _dec(l["pu_applique_ht"], "0")
    if est_ligne_jours(l):
        v = q * _dec(l.get("nb_jours")) * _dec(l.get("nb_personnes")) * pu
    else:
        v = q * pu
    return v.quantize(Decimal("1"), rounding=ROUND_HALF_UP)


def qte_texte(l: dict) -> str:
    """Quantité affichée : '13' pour une fourniture, '15 (5*3)' pour de la main-d'œuvre."""
    if est_ligne_jours(l):
        j, p = _dec(l.get("nb_jours")), _dec(l.get("nb_personnes"))
        return f"{nb(_dec(l['quantite']) * j * p)} ({nb(j)}*{nb(p)})"
    return nb(l["quantite"])


_U = ["zéro", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix", "onze",
      "douze", "treize", "quatorze", "quinze", "seize", "dix-sept", "dix-huit", "dix-neuf"]
_D = {2: "vingt", 3: "trente", 4: "quarante", 5: "cinquante", 6: "soixante"}


def _moins_de_cent(n: int, final: bool) -> str:
    if n < 20:
        return _U[n]
    d, u = divmod(n, 10)
    if d in _D:
        if u == 0:
            return _D[d]
        return f"{_D[d]} et un" if u == 1 else f"{_D[d]}-{_U[u]}"
    if d == 7:
        return "soixante et onze" if u == 1 else f"soixante-{_U[10 + u]}"
    if d == 8:
        return "quatre-vingts" if (u == 0 and final) else ("quatre-vingt" if u == 0 else f"quatre-vingt-{_U[u]}")
    return f"quatre-vingt-{_U[10 + u]}"


def _moins_de_mille(n: int, final: bool) -> str:
    c, r = divmod(n, 100)
    if c == 0:
        return _moins_de_cent(r, final)
    centaines = "cent" if c == 1 else f"{_U[c]} cent"
    if r == 0:
        return centaines + ("s" if (c > 1 and final) else "")
    return f"{centaines} {_moins_de_cent(r, final)}"


def en_lettres(n) -> str:
    n = int(n)
    if n == 0:
        return "zéro"
    if n < 0:
        return "moins " + en_lettres(-n)
    morceaux = []
    milliards, reste = divmod(n, 1_000_000_000)
    millions, reste = divmod(reste, 1_000_000)
    milliers, unites = divmod(reste, 1000)
    if milliards:
        morceaux.append(f"{_moins_de_mille(milliards, True)} milliard{'s' if milliards > 1 else ''}")
    if millions:
        morceaux.append(f"{_moins_de_mille(millions, True)} million{'s' if millions > 1 else ''}")
    if milliers:
        morceaux.append("mille" if milliers == 1 else f"{_moins_de_mille(milliers, False)} mille")
    if unites:
        morceaux.append(_moins_de_mille(unites, True))
    return " ".join(morceaux)


# ======================================================================
#  PDF
# ======================================================================
def _date(x) -> str:
    if x is None:
        return ""
    if isinstance(x, (datetime, date)):
        return x.strftime("%Y-%m-%d")
    return str(x)[:10]


def _echeance(doc: dict) -> str:
    if doc["type_document"] == "FACTURE":
        return _date(doc.get("date_echeance"))
    if doc["type_document"] == "DEVIS" and doc.get("duree_validite_jours"):
        base = doc.get("date_emission") or doc.get("date_creation")
        if isinstance(base, str):
            base = datetime.fromisoformat(base[:10])
        if isinstance(base, datetime):
            base = base.date()
        return _date(base + timedelta(days=int(doc["duree_validite_jours"])))
    return ""


def _image(chemin, max_w, max_h):
    if not chemin:
        return None
    for base in (DOSSIER_IMAGES, os.getcwd(), ""):
        p = os.path.join(base, chemin) if base else chemin
        if os.path.isfile(p):
            try:
                w, h = ImageReader(p).getSize()
                r = min(max_w / w, max_h / h)
                return Image(p, width=w * r, height=h * r)
            except Exception:
                return None
    return None


def _adresse(a: dict | None) -> str:
    if not a:
        return ""
    return ", ".join(x for x in [a.get("rue"), a.get("ville"), "Cameroun"] if x)


def _multi(texte) -> str:
    return escape(str(texte or "")).replace("\r", "").replace("\n", "<br/>")


def generer_pdf(doc: dict, ent: dict) -> bytes:
    """doc : dictionnaire renvoyé par charger_document() ; ent : ligne de la table entreprise."""
    def S(**kw):
        base = dict(fontName="Helvetica", fontSize=8.5, leading=11)
        base.update(kw)
        return ParagraphStyle("s", **base)

    normal, droite = S(), S(alignment=TA_RIGHT)
    centre_b = S(alignment=TA_CENTER, fontName="Helvetica-Bold")
    petit_i = ParagraphStyle("i", fontName="Helvetica-BoldOblique", fontSize=8.5, leading=11)
    P = lambda t, st=normal: Paragraph(t, st)

    type_doc = doc["type_document"]
    est_facture = type_doc == "FACTURE"
    tot = doc["totaux"]
    elements = []

    # ---------- en-tête ----------
    logo = _image(ent.get("logo"), 40 * mm, 26 * mm) or ""
    lignes_ent = [f"<font size=14><b>{escape(str(ent.get('raison_sociale') or ''))}</b></font>"]
    if ent.get("coordonnees"):
        lignes_ent.append(_multi(ent["coordonnees"]))
    if ent.get("niu"):
        lignes_ent.append(f"NIU{MENTION_FICTIF} : {escape(str(ent['niu']))}")
    if ent.get("rccm"):
        lignes_ent.append(f"RCCM{MENTION_FICTIF} : {escape(str(ent['rccm']))}")
    boite = [P(f"<b>{type_doc}</b>", centre_b), P(f"<b>N° {escape(doc['numero'] or '')}</b>", centre_b),
             P(f"<b>Date : {_date(doc.get('date_emission') or doc.get('date_creation'))}</b>", centre_b)]
    if _echeance(doc):
        boite.append(P(f"<b>Échéance : {_echeance(doc)}</b>", centre_b))
    t_boite = Table([[b] for b in boite], colWidths=[44 * mm])
    t_boite.setStyle(TableStyle([("BOX", (0, 0), (-1, -1), 1.5, TRAIT), ("BACKGROUND", (0, 0), (-1, -1), BEIGE),
                                 ("TOPPADDING", (0, 0), (-1, -1), 2), ("BOTTOMPADDING", (0, 0), (-1, -1), 2)]))
    entete = Table([[logo, P("<br/>".join(lignes_ent)), t_boite]], colWidths=[42 * mm, 92 * mm, 46 * mm])
    entete.setStyle(TableStyle([("VALIGN", (0, 0), (-1, -1), "TOP")]))
    elements += [entete, Spacer(1, 6 * mm)]

    # ---------- client / lieu d'exécution ----------
    c = doc["client"]
    gauche = ["Facturer à :", f"Client : {escape(c['nom_client'])}", f"Code client : {escape(c['code_client'])}"]
    if _adresse(doc.get("adresse_facturation")):
        gauche.append(f"Adresse : {escape(_adresse(doc['adresse_facturation']))}")
    if c.get("niu_client"):
        gauche.append(f"NIU : {escape(c['niu_client'])}")
    liv = doc.get("adresse_livraison") or doc.get("adresse_facturation") or {}
    droite_l = []
    if liv.get("quartier"):
        droite_l.append(f"Lieu d'exécution : {escape(liv['quartier'])}")
    if _adresse(liv):
        droite_l.append(f"Adresse : {escape(_adresse(liv))}")
    if doc.get("ref_origine"):
        droite_l.append(f"{escape(doc['ref_origine_label'])} : {escape(doc['ref_origine'])}")
    if doc.get("motif_avoir"):
        droite_l.append(f"Motif : {escape(doc['motif_avoir'])}")
    bloc_client = Table([[P("<br/>".join(gauche)), P("<br/>".join(droite_l))]], colWidths=[90 * mm, 90 * mm])
    bloc_client.setStyle(TableStyle([("BOX", (0, 0), (-1, -1), 1, TRAIT), ("LINEAFTER", (0, 0), (0, 0), 1, TRAIT),
                                     ("VALIGN", (0, 0), (-1, -1), "TOP"), ("TOPPADDING", (0, 0), (-1, -1), 4),
                                     ("BOTTOMPADDING", (0, 0), (-1, -1), 5)]))
    elements += [bloc_client, Spacer(1, 6 * mm)]

    # ---------- tableau des lignes ----------
    rows = [[P("<b>N°</b>", centre_b), P("<b>Désignation</b>", centre_b), P("<b>Unité</b>", centre_b),
             P("<b>Qté</b>", centre_b), P("<b>P.U. HT</b>", centre_b), P("<b>Montant HT</b>", centre_b)]]
    style = [("GRID", (0, 0), (-1, -1), 0.6, TRAIT), ("BACKGROUND", (0, 0), (-1, 0), GRIS),
             ("VALIGN", (0, 0), (-1, -1), "MIDDLE"), ("TOPPADDING", (0, 0), (-1, -1), 1.5),
             ("BOTTOMPADDING", (0, 0), (-1, -1), 1.5)]
    romains = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
    for i, sec in enumerate(doc["sections"]):
        titre = escape(sec["titre_section"])
        if "main" in sec["titre_section"].lower() and any(est_ligne_jours(l) for l in sec["lignes"]):
            titre += " (jours * personnes * prix journalier)"
        rows.append([P(f"<b>{romains[i] if i < len(romains) else i + 1} - {titre}</b>"), "", "", "", "", ""])
        r = len(rows) - 1
        style += [("SPAN", (0, r), (-1, r)), ("BACKGROUND", (0, r), (-1, r), GRIS)]
        for n, l in enumerate(sec["lignes"], 1):
            rows.append([P(str(n)), P(escape(l["libelle_ligne"])),
                         P(escape(str(l.get("code_unite") or "")), normal), P(qte_texte(l), droite),
                         P(nb(l["pu_applique_ht"]), droite), P(nb(l["montant"]), droite)])
        rows.append([P(f"Sous-total {romains[i] if i < len(romains) else i + 1} :"), "", "", "", "",
                     P(f"<b>{nb(sec['sous_total'])}</b>", droite)])
        r = len(rows) - 1
        style += [("SPAN", (0, r), (4, r)), ("BACKGROUND", (0, r), (-1, r), GRIS)]
    rows.append([""] * 6)
    t_lignes = Table(rows, colWidths=[10 * mm, 68 * mm, 16 * mm, 26 * mm, 26 * mm, 34 * mm], repeatRows=1)
    t_lignes.setStyle(TableStyle(style))
    elements += [t_lignes, Spacer(1, 6 * mm)]

    # ---------- totaux + montant en lettres ----------
    taux_remise = Decimal(str(doc.get("taux_remise") or 0))
    lib_remise = f"Remise {nb(taux_remise)}%" if taux_remise > 0 else "Remise"
    lib_tva = "TVA (exonéré)" if doc.get("exonere") else f"TVA {nb(doc['taux_tva'])}%"
    lt = [[P("Total HT brut", droite), P(nb(tot["total_ht_brut"]), droite)],
          [P(lib_remise, droite), P(("-" if tot["remise_ht"] else "") + nb(tot["remise_ht"]), droite)],
          [P("<b>Net HT</b>", droite), P(f"<b>{nb(tot['net_ht'])}</b>", droite)],
          [P(lib_tva, droite), P(nb(tot["montant_tva"]), droite)],
          [P("<b>TOTAL TTC</b>", droite), P(f"<b>{nb(tot['total_ttc'])}</b>", droite)]]
    if est_facture:
        lt += [[P("Déjà réglé", droite), P(nb(doc.get("paye", 0)), droite)],
               [P("<b>Reste à payer</b>", droite), P(f"<b>{nb(doc.get('reste', 0))}</b>", droite)]]
    t_tot = Table(lt, colWidths=[30 * mm, 28 * mm])
    t_tot.setStyle(TableStyle([("TOPPADDING", (0, 0), (-1, -1), 1.5), ("BOTTOMPADDING", (0, 0), (-1, -1), 1.5)]))
    lettres = en_lettres(tot["total_ttc"])
    t_bas = Table([[P(f"Arrêté à la somme de :<br/>{escape(lettres)} francs CFA"), t_tot]], colWidths=[118 * mm, 62 * mm])
    t_bas.setStyle(TableStyle([("BOX", (0, 0), (0, 0), 1, TRAIT), ("BACKGROUND", (1, 0), (1, 0), GRIS),
                               ("VALIGN", (0, 0), (0, 0), "MIDDLE"), ("LEFTPADDING", (0, 0), (0, 0), 6),
                               ("VALIGN", (1, 0), (1, 0), "TOP"), ("RIGHTPADDING", (1, 0), (1, 0), 6)]))
    elements += [t_bas, Spacer(1, 7 * mm)]

    # ---------- conditions de paiement + cachet / signature ----------
    cond = ["Conditions de paiement :"]
    if ent.get("banque_et_rib"):
        cond.append(_multi(ent["banque_et_rib"]))
    droite_sig = []
    cachet = _image(ent.get("cachet"), 28 * mm, 28 * mm)
    signature = _image(ent.get("signature"), 55 * mm, 24 * mm)
    if cachet:
        droite_sig.append([cachet])
    droite_sig.append([P(f"<font color='#777777'><b>{escape((doc.get('utilisateur') or '').upper())}</b></font>", centre_b)])
    if signature:
        droite_sig.append([signature])
    t_sig = Table(droite_sig, colWidths=[88 * mm])
    t_sig.setStyle(TableStyle([("ALIGN", (0, 0), (-1, -1), "CENTER")]))
    t_fin = Table([[P("<br/>".join(cond)), t_sig]], colWidths=[90 * mm, 90 * mm], rowHeights=[52 * mm])
    t_fin.setStyle(TableStyle([("BOX", (0, 0), (-1, -1), 1, TRAIT), ("LINEAFTER", (0, 0), (0, 0), 1, TRAIT),
                               ("VALIGN", (0, 0), (0, 0), "MIDDLE"), ("VALIGN", (1, 0), (1, 0), "TOP"),
                               ("LEFTPADDING", (0, 0), (0, 0), 6)]))
    elements += [t_fin, Spacer(1, 8 * mm)]
    if ent.get("conditions"):
        elements.append(P(_multi(ent["conditions"]), petit_i))

    # ---------- construction ----------
    def decor(canvas, _doc):
        canvas.saveState()
        canvas.setFont("Helvetica", 7)
        canvas.drawCentredString(A4[0] / 2, A4[1] - 8 * mm, NOTE_PEDAGOGIQUE)
        canvas.drawCentredString(A4[0] / 2, 8 * mm, NOTE_PEDAGOGIQUE)
        canvas.restoreState()
        

    buf = io.BytesIO()
    pdf = SimpleDocTemplate(buf, pagesize=A4, leftMargin=15 * mm, rightMargin=15 * mm,
                            topMargin=15 * mm, bottomMargin=15 * mm, title=f"{type_doc} {doc['numero']}")
    pdf.build(elements, onFirstPage=decor, onLaterPages=decor)
    return buf.getvalue()