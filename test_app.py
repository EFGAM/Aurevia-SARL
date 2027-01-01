"""Tests de bout en bout de l'application (client de test Flask) : rôles, CRUD, devis -> facture -> règlement -> avoir, PDF.
Bac à sable : PYTHONPATH=tests/fake_psycopg T_DB=af python -m pytest tests/test_app.py   (sur ta machine : vrai psycopg)."""
import os, sys, re, io
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import pytest
import app as A
import db

MDP = {"admin": "Admin#2026", "commercial1": "Commercial#2026", "comptable1": "Comptable#2026", "lecteur1": "Lecteur#2026"}


def client(login=None):
    c = A.app.test_client()
    with c.session_transaction() as s:
        s["csrf"] = "tok"
    if login:
        r = c.post("/login", data={"login": login, "mdp": MDP[login], "_csrf": "tok"})
        assert r.status_code == 302, r.data[:200]
        with c.session_transaction() as s:
            s["csrf"] = "tok"                      # le login renouvelle le jeton : on le refixe pour les tests
    return c


def P(c, url, **data):
    data["_csrf"] = "tok"
    return c.post(url, data=data)


def test_login_refuse_et_accepte():
    c = client()
    r = c.post("/login", data={"login": "admin", "mdp": "mauvais", "_csrf": "tok"})
    assert r.status_code == 200 and "incorrects".encode() in r.data
    assert client("admin").get("/").status_code == 200
    assert client().get("/clients").status_code == 302                      # non connecté => login


def test_csrf_obligatoire():
    c = client("admin")
    assert c.post("/logout", data={}).status_code == 400


def test_hashes_reels():
    for u in db.lister_utilisateurs():
        pass
    with db.connexion() as cn, cn.cursor() as cur:
        cur.execute("SELECT hash_mot_de_passe FROM utilisateur")
        assert all(r["hash_mot_de_passe"].startswith(("scrypt:", "pbkdf2:")) for r in cur.fetchall())


def test_matrice_des_roles():
    # lecteur : consulte, ne modifie rien
    c = client("lecteur1")
    assert c.get("/devis").status_code == 200
    assert c.get("/devis/nouveau").status_code == 403
    assert c.get("/entreprise").status_code == 403
    assert c.post("/api/document/1/emettre", headers={"X-CSRF": "tok"}).status_code == 403
    # commercial : crée des devis, ne touche pas aux factures
    c = client("commercial1")
    assert c.get("/devis/nouveau").status_code == 200
    assert c.get("/utilisateurs").status_code == 403
    idf = _id("FAC-2026-0001")
    assert c.post(f"/document/{idf}/reglement", data={"_csrf": "tok", "montant": "1", "mode": "ESPECES"}).status_code == 403
    # comptable : ni devis, ni catalogue
    c = client("comptable1")
    assert c.get("/devis/nouveau").status_code == 403
    assert c.get("/articles/nouveau").status_code == 403


def _id(numero):
    with db.connexion() as cn, cn.cursor() as cur:
        cur.execute("SELECT id_document FROM document WHERE numero=%s", (numero,))
        return int(cur.fetchone()["id_document"])


def _devis(c, **extra):
    corps = {"code_client": "C001", "id_adresse_facturation": _adr("C001"), "id_adresse_execution": "", "duree_validite": "30",
             "remise_type": "POURCENT", "remise_valeur": "2", "exonere": False, "motif_exoneration": "",
             "sections": [{"titre": "I – Fournitures", "lignes": [{"ref_article": "ART-001", "qte": "13", "pu": "4500"}]},
                          {"titre": "II – Main-d'œuvre", "lignes": [{"ref_article": "MO-001", "jours": "5", "pers": "3", "pu": "10000"}]}]}
    corps.update(extra)
    return c.post("/api/devis", json=corps, headers={"X-CSRF": "tok"})


def _adr(code):
    with db.connexion() as cn, cn.cursor() as cur:
        cur.execute("SELECT min(id_adresse) AS a FROM adresse WHERE code_client=%s AND nature_adresse='FACTURATION'", (code,))
        return int(cur.fetchone()["a"])


def test_cycle_complet():
    com, cpt = client("commercial1"), client("comptable1")
    r = _devis(com)
    assert r.status_code == 200, r.data
    j = r.get_json(); idd = j["id_document"]
    # 58 500 + 150 000 = 208 500 ; remise 2 % = 4 170 ; net 204 330 ; TVA 39 334 ; TTC 243 664
    assert j["totaux"] == {"ht_brut": 208500, "remise": 4170, "net_ht": 204330, "tva": 39334, "ttc": 243664}
    # le comptable ne peut pas émettre un devis ; le commercial ne peut pas émettre une facture
    assert cpt.post(f"/api/document/{idd}/emettre", headers={"X-CSRF": "tok"}).status_code == 403
    r = com.post(f"/api/document/{idd}/emettre", headers={"X-CSRF": "tok"}); assert r.status_code == 200
    assert re.fullmatch(r"DEV-\d{4}-\d{4}", r.get_json()["numero"])
    assert com.post(f"/api/document/{idd}/emettre", headers={"X-CSRF": "tok"}).status_code == 422     # déjà émis
    # duplication
    r = P(com, f"/document/{idd}/dupliquer"); assert r.status_code == 302
    # accepter puis convertir
    assert P(cpt, f"/document/{idd}/convertir").status_code == 302                                      # pas encore ACCEPTE -> message
    P(com, f"/document/{idd}/statut", statut="ACCEPTE")
    assert P(com, f"/document/{idd}/convertir").status_code == 403                                      # commercial refusé (RG-19)
    r = P(cpt, f"/document/{idd}/convertir"); assert r.status_code == 302
    idf = int(r.headers["Location"].rsplit("/", 1)[1])
    r = cpt.post(f"/api/document/{idf}/emettre", headers={"X-CSRF": "tok"}); assert r.status_code == 200, r.data
    assert r.get_json()["numero"].startswith("FAC-")
    assert com.post(f"/api/document/{idf}/emettre", headers={"X-CSRF": "tok"}).status_code == 403
    # règlements : 100 000 puis dépassement refusé puis solde
    P(cpt, f"/document/{idf}/reglement", montant="100000", mode="VIREMENT", date="2026-12-20", ref="VIR-1")
    r = cpt.post(f"/document/{idf}/reglement", data={"_csrf": "tok", "montant": "999999", "mode": "ESPECES", "date": "2026-12-21"}, follow_redirects=True)
    assert "RG-18".encode() in r.data
    d = db.lire_document(idf)
    assert int(d["reste"]["reste_a_payer"]) == 143664 and d["statut"] == "PARTIELLE"
    # avoir partiel : 5 fournitures sur 13 -> 22 500 HT ; remise 2 % = 450 ; net 22 050 ; TVA 4 245 ; TTC 26 295
    r = cpt.post(f"/document/{idf}/avoir", data={"_csrf": "tok", "motif": "Retour de 5 disjoncteurs", "mode": "partiel",
                                                 "c_1-1": "1", "q_1-1": "5"})
    assert r.status_code == 302, r.data
    ida = int(r.headers["Location"].rsplit("/", 1)[1])
    assert db.lire_document(ida)["totaux"]["total_ttc"] == 26295
    r = cpt.post(f"/api/document/{ida}/emettre", headers={"X-CSRF": "tok"}); assert r.status_code == 200, r.data
    assert r.get_json()["numero"].startswith("AV-")
    assert int(db.lire_document(idf)["reste"]["reste_a_payer"]) == 143664 - 26295
    # PDF des trois documents
    for i in (idd, idf, ida):
        r = cpt.get(f"/document/{i}/pdf")
        assert r.status_code == 200 and r.data[:4] == b"%PDF" and len(r.data) < 1_000_000


def test_clients_et_catalogue():
    c = client("commercial1")
    r = c.post("/clients/nouveau", data={"_csrf": "tok", "type_client": "PM", "nom_client": "Test SARL (fictif)", "niu_client": "",
                                         "ville": "Rostov"}, follow_redirects=True)
    assert "NIU est obligatoire".encode() in r.data
    r = c.post("/clients/nouveau", data={"_csrf": "tok", "type_client": "PM", "nom_client": "Test SARL (fictif)", "niu_client": "M999999999999Z (fictif)",
                                         "ville": "Rostov", "email": "a@test.example"}, follow_redirects=True)
    assert "Client C026 créé".encode() in r.data
    assert b"Test SARL" in c.get("/clients?q=test").data                         # recherche par nom
    assert b"Test SARL" not in c.get("/clients?q=zzzz").data
    P(c, "/clients/C026/archive", archive="1")
    assert b"Test SARL" not in c.get("/clients").data and b"Test SARL" in c.get("/clients?archives=1").data
    # article : doublon refusé (CT-04 côté application), prix 0 refusé (CT-03)
    r = c.post("/articles/nouveau", data={"_csrf": "tok", "designation": "Disjoncteur DPN 16A", "nature_article": "PRODUIT", "prix_catalogue_ht": "5000",
                                          "code_unite": "U", "code_famille": "PRO"}, follow_redirects=True)
    assert "déjà cette désignation".encode() in r.data
    r = c.post("/articles/nouveau", data={"_csrf": "tok", "designation": "Truc", "nature_article": "PRODUIT", "prix_catalogue_ht": "0",
                                          "code_unite": "U", "code_famille": "PRO"}, follow_redirects=True)
    assert b"strictement positif" in r.data
    r = c.post("/articles/nouveau", data={"_csrf": "tok", "designation": "Pince multiprise", "nature_article": "PRODUIT", "prix_catalogue_ht": "7500",
                                          "code_unite": "U", "code_famille": "OUT"}, follow_redirects=True)
    assert b"Pince multiprise" in c.get("/articles?q=pince").data


def test_entreprise_et_exports():
    a = client("admin")
    assert b"Aurevia" in a.get("/entreprise").data
    r = a.post("/entreprise", data={"_csrf": "tok", "raison_sociale": "Aurevia Solutions SARL", "sigle": "AUREVIA", "forme_juridique": "SARL",
               "capital": "1000000", "quartier": "EFGAM", "ville": "Rostov", "telephone": "+237 600 00 00 01", "email": "vrai@gmail.com",
               "niu": "x", "rccm": "y", "banque": "b", "rib": "r", "conditions_generales": "c"}, follow_redirects=True)
    assert b".example" in r.data
    assert a.get("/journal").status_code == 200
    csv_ = a.get("/export/factures.csv").data.decode("utf-8-sig")
    assert csv_.startswith("numero;statut") and "FAC-2026-0001" in csv_


def test_pdf_ct01_contenu():
    """Le PDF du devis de référence contient le total CT-01, le montant en lettres et la mention pédagogique."""
    import subprocess, tempfile
    c = client("lecteur1")
    r = c.get(f"/document/{_id('DEV-2026-0001')}/pdf")
    f = tempfile.NamedTemporaryFile(suffix=".pdf", delete=False); f.write(r.data); f.close()
    from pypdf import PdfReader
    txt = "".join(p.extract_text() for p in PdfReader(f.name).pages)
    assert "894 017" in txt and "quatre-vingt-quatorze mille dix-sept francs CFA" in txt
    assert "projet pédagogique ENSPY" in txt and "Page 1/1" in txt
    assert "Slogan" not in txt and "SPÉCIMEN" in txt and "République du Cameroun" not in txt
