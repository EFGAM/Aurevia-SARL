"""Parité exacte Python <-> JavaScript sur des milliers de cas aléatoires."""
import json, os, random, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from calcul import *

HERE = os.path.dirname(__file__)

def cas_aleatoires(n, graine=2026):
    rnd = random.Random(graine)
    out = []
    for i in range(n):
        sections = []
        for _ in range(rnd.randint(1, 4)):
            lignes = []
            for _ in range(rnd.randint(0, 6)):
                if rnd.random() < 0.3:
                    lignes.append({"genre":"MO","jours_c":rnd.choice([100,150,250,rnd.randint(1,4000)]),
                                   "pers":rnd.randint(1,12),"pu":rnd.choice([10000,12500,rnd.randint(1,500000)])})
                else:
                    lignes.append({"genre":"F","qte_c":rnd.choice([100,150,250,50,rnd.randint(1,300000)]),
                                   "pu":rnd.choice([1,1500,4500,rnd.randint(1,9_000_000)])})
            sections.append(lignes)
        t = rnd.choice(["POURCENT","POURCENT","MONTANT"])
        v = rnd.choice([0,200,1000,550,rnd.randint(0,10000)]) if t == "POURCENT" else rnd.randint(0, 200000)
        out.append({"kind":"calc","id":i,"sections":sections,"type":t,"valeur_c":v,
                    "taux_c":rnd.choice([1925,1925,0,1000,rnd.randint(0,10000)]),"exonere":rnd.random()<0.15})
    return out

def test_parite_calculs_et_lettres():
    cas = cas_aleatoires(4000)
    # le montant remise MONTANT ne doit pas dépasser le HT brut (validé par l'appli) -> on borne
    for c in cas:
        if c["type"] == "MONTANT":
            ht = calculer_document(c["sections"], "POURCENT", 0, 0, False)["ht_brut"]
            c["valeur_c"] = min(c["valeur_c"], ht)
    base = len(cas)
    rnd = random.Random(7)
    nombres = list(range(0, 1200)) + [rnd.randint(0, 10**11) for _ in range(3000)] + \
              [10**k + d for k in range(3, 12) for d in (0, 1, 80, 81, 99, 100, 180, 200)]
    for j, n in enumerate(nombres):
        cas.append({"kind":"lettres","id":base + j,"n":n})
    textes = ["", " ", "2", "2,5", "2.5", "2,", "0", "0,00", "13", "1 500", "1 500", "007", "2,555", "abc", "-2",
              "1,2,3", ".5", "5.", "1e3", "２"]
    b2 = len(cas)
    for j, t in enumerate(textes):
        for dec in (0, 2):
            cas.append({"kind":"lire","id":b2 + len(cas) + j * 2 + dec,"txt":t,"dec":dec})
    for k, c in enumerate(cas): c["id"] = k
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        json.dump(cas, f); chemin = f.name
    res = json.loads(subprocess.run(["node", os.path.join(HERE, "parite.js"), chemin],
                                    capture_output=True, text=True, check=True).stdout)
    assert len(res) == len(cas)
    for c, r in zip(cas, res):
        if c["kind"] == "lettres":
            assert r["lettres"] == nombre_en_lettres(c["n"]), c["n"]
        elif c["kind"] == "lire":
            py = lire_decimal(c["txt"], c["dec"])
            assert r["val"] == (None if py is None else str(py)), (c["txt"], c["dec"], r["val"], py)
        else:
            py = calculer_document(c["sections"], c["type"], c["valeur_c"], c["taux_c"], c["exonere"])
            assert r["montants"] == [[str(x) for x in m] for m in py["montants"]]
            assert r["sous_totaux"] == [str(x) for x in py["sous_totaux"]]
            for cle in ("ht_brut","remise","net_ht","tva","ttc"):
                assert r[cle] == str(py[cle]), (c["id"], cle, r[cle], py[cle])
            assert r["lettres"] == montant_en_lettres(py["ttc"])
