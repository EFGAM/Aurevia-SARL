import sys, os
sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from calcul import *

def test_ct02_lettres():
    cas = {21:"vingt et un",201:"deux cent un",71:"soixante et onze",80000:"quatre-vingt mille",
           80:"quatre-vingts",180000:"cent quatre-vingt mille",81:"quatre-vingt-un",200000:"deux cent mille",
           91:"quatre-vingt-onze",1988000:"un million neuf cent quatre-vingt-huit mille",
           180:"cent quatre-vingts",2000000:"deux millions",200:"deux cents",
           5594500:"cinq millions cinq cent quatre-vingt-quatorze mille cinq cents"}
    for n, att in cas.items():
        assert nombre_en_lettres(n) == att, (n, nombre_en_lettres(n), att)

def test_divers_lettres():
    assert nombre_en_lettres(0) == "zéro"
    assert nombre_en_lettres(1000) == "mille"
    assert nombre_en_lettres(1001) == "mille un"
    assert nombre_en_lettres(2000) == "deux mille"
    assert nombre_en_lettres(100) == "cent"
    assert nombre_en_lettres(77) == "soixante-dix-sept"
    assert nombre_en_lettres(99) == "quatre-vingt-dix-neuf"
    assert nombre_en_lettres(1000000) == "un million"
    assert nombre_en_lettres(80000000) == "quatre-vingts millions"
    assert nombre_en_lettres(300000) == "trois cent mille"
    assert montant_en_lettres(894017) == "huit cent quatre-vingt-quatorze mille dix-sept francs CFA"
    assert montant_en_lettres(1) == "un franc CFA"

def ct01():
    F = lambda q, pu: {"genre":"F","qte_c":q*100,"pu":pu}
    MO = lambda j, p, pj: {"genre":"MO","jours_c":j*100,"pers":p,"pu":pj}
    return [[F(13,4500),F(9,25000),F(23,1500),F(28,1500),F(4,20000)],[MO(5,3,10000),MO(7,2,12500)]]

def test_ct01():
    r = calculer_document(ct01(), "POURCENT", 200, 1925, False)
    assert r["montants"][0] == [58500,225000,34500,42000,80000]
    assert r["montants"][1] == [150000,175000]
    assert r["sous_totaux"] == [440000, 325000]
    assert (r["ht_brut"], r["remise"], r["net_ht"], r["tva"], r["ttc"]) == (765000,15300,749700,144317,894017)

def test_exonere_et_remise_montant():
    r = calculer_document(ct01(), "MONTANT", 65000, 1925, True)
    assert (r["ht_brut"], r["remise"], r["net_ht"], r["tva"], r["ttc"]) == (765000,65000,700000,0,700000)

def test_half_up():
    # 0,5 FCFA arrondi vers le haut : 1 x 0,5 -> 1 ; 3 x 0,5... q=0.50, pu=1 -> 0,5 -> 1
    assert montant_fourniture(50, 1) == 1
    assert montant_fourniture(49, 1) == 0
    assert montant_fourniture(250, 3) == 8       # 2,5 x 3 = 7,5 -> 8
    # TVA 144317,25 -> 144317 ; 100 x 19,25 % = 19,25 -> 19 ; 2 x 19,25 % = 0,385 -> 0 ; 130 -> 25,025 -> 25
    assert montant_tva(749700, 1925, False) == 144317
    assert montant_tva(2600, 1925, False) == 501   # 500,5 -> 501 (demi vers le haut)

def test_lecture():
    assert lire_decimal("2,5") == 250 and lire_decimal("2.5") == 250 and lire_decimal("13") == 1300
    assert lire_decimal("1 500", 0) == 1500 and lire_decimal("1\u00a0500", 0) == 1500
    assert lire_decimal("2,") == 200                      # « 2, » en cours de frappe = 2
    for mauvais in ["", " ", "abc", "-2", "2,555", "1,2,3", ".5", "1e3", "\uff12"]:
        assert lire_decimal(mauvais) is None, mauvais
    assert lire_entier("1,5") is None and lire_entier("25 000") == 25000
