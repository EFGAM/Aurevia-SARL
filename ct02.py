"""CT-02 : montant en lettres — les 14 cas du cahier."""
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import calcul as C
CAS = [(21,"vingt et un"),(71,"soixante et onze"),(80,"quatre-vingts"),(81,"quatre-vingt-un"),(91,"quatre-vingt-onze"),
 (180,"cent quatre-vingts"),(201,"deux cent un"),(200,"deux cents"),(80000,"quatre-vingt mille"),(180000,"cent quatre-vingt mille"),
 (200000,"deux cent mille"),(1988000,"un million neuf cent quatre-vingt-huit mille"),(2000000,"deux millions"),
 (5594500,"cinq millions cinq cent quatre-vingt-quatorze mille cinq cents")]
ok = 0
for n, att in CAS:
    got = C.nombre_en_lettres(n)
    print(("OK    " if got == att else "ÉCHEC "), n, "->", got)
    ok += got == att
print(f"CT-02 : {ok}/14")
t = C.montant_en_lettres(894017)
print("Montant TTC CT-01 :", t)
sys.exit(0 if ok == 14 and t.startswith("huit cent quatre-vingt-quatorze mille dix-sept francs CFA") else 1)
