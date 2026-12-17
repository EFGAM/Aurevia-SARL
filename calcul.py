"""Moteur de calcul AureviaFact — règles du cahier des charges §8.

Tout se fait en ENTIERS (jamais de float) pour respecter « au franc près » :
  - quantités / jours / taux de remise : saisis avec au plus 2 décimales,
    stockés en centièmes (entiers) ;
  - prix et montants : entiers en FCFA ;
  - arrondi : à l'unité, demi-unité vers le haut (half-up), UNE SEULE FOIS par
    grandeur (montant de ligne, remise, TVA).

Le même algorithme est écrit en JavaScript dans static/calcul.js ; les tests
vérifient que les deux donnent exactement les mêmes résultats.
"""

import re

# --------------------------------------------------------------------------
# Lecture des nombres saisis
# --------------------------------------------------------------------------
_SPACES = re.compile(r"[\s  ]")


def lire_decimal(texte, max_dec=2):
    """'2,5' / '2.5' / '1 500' -> entier mis à l'échelle 10**max_dec.

    Renvoie None si le texte est vide ou invalide (négatif, lettres, trop de
    décimales...).  Exemple (max_dec=2) : '2,5' -> 250 ; '13' -> 1300.
    """
    if texte is None:
        return None
    s = _SPACES.sub("", str(texte)).replace(",", ".")
    if s == "":
        return None
    m = re.fullmatch(r"([0-9]+)(?:\.([0-9]*))?", s)   # chiffres ASCII seulement (comme en JS)
    if not m:
        return None
    ent, dec = m.group(1), (m.group(2) or "")
    if len(dec) > max_dec:
        return None
    dec = dec.ljust(max_dec, "0")
    return int(ent) * 10 ** max_dec + (int(dec) if dec else 0)


def lire_entier(texte):
    """'25 000' -> 25000 ; décimales refusées (prix et montants en FCFA entiers)."""
    v = lire_decimal(texte, 0)
    return v


def _div_half_up(num, den):
    """Division entière arrondie à l'entier le plus proche, 0,5 vers le haut
    (valeurs positives uniquement)."""
    return (num + den // 2) // den


# --------------------------------------------------------------------------
# Formules du §8
# --------------------------------------------------------------------------
def montant_fourniture(qte_c, pu):
    """montant(l) = q x pu, arrondi à l'unité.  qte_c en centièmes."""
    return _div_half_up(qte_c * pu, 100)


def montant_main_oeuvre(jours_c, personnes, pj):
    """montant(l) = j x p x pj (jours en centièmes, personnes entier)."""
    return _div_half_up(jours_c * personnes * pj, 100)


def montant_remise(ht_brut, type_remise, valeur_c):
    """R(D) = arrondi(HTbrut x r/100) ou montant saisi.

    type_remise : 'POURCENT' (valeur_c = pourcentage en centièmes, ex 2 % = 200)
                  ou 'MONTANT' (valeur_c = montant entier, échelle 1)."""
    if type_remise == "POURCENT":
        return _div_half_up(ht_brut * valeur_c, 10000)
    return valeur_c


def montant_tva(net_ht, taux_c, exonere):
    """TVA(D) = arrondi(HTnet x taux/100), 0 si exonéré.  taux_c en centièmes
    (19,25 % -> 1925)."""
    if exonere:
        return 0
    return _div_half_up(net_ht * taux_c, 10000)


def calculer_document(sections, type_remise, valeur_c, taux_c, exonere):
    """Calcule tout le devis.

    sections : liste de listes de lignes ; une ligne est un dict
        {"genre": "F", "qte_c": int, "pu": int}                    (fourniture)
        {"genre": "MO", "jours_c": int, "pers": int, "pu": int}    (main-d'œuvre)
    Renvoie un dict : lignes (montants par section), sous_totaux, ht_brut,
    remise, net_ht, tva, ttc.
    """
    montants, sous_totaux = [], []
    for lignes in sections:
        m = []
        for l in lignes:
            if l["genre"] == "MO":
                m.append(montant_main_oeuvre(l["jours_c"], l["pers"], l["pu"]))
            else:
                m.append(montant_fourniture(l["qte_c"], l["pu"]))
        montants.append(m)
        sous_totaux.append(sum(m))
    ht_brut = sum(sous_totaux)
    remise = montant_remise(ht_brut, type_remise, valeur_c)
    net_ht = ht_brut - remise
    tva = montant_tva(net_ht, taux_c, exonere)
    return {
        "montants": montants,
        "sous_totaux": sous_totaux,
        "ht_brut": ht_brut,
        "remise": remise,
        "net_ht": net_ht,
        "tva": tva,
        "ttc": net_ht + tva,
    }


# --------------------------------------------------------------------------
# Montant en lettres (EF-06, CT-02) — orthographe traditionnelle du cahier
# --------------------------------------------------------------------------
_UNITES = ["zéro", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit",
           "neuf", "dix", "onze", "douze", "treize", "quatorze", "quinze", "seize"]
_DIZAINES = {2: "vingt", 3: "trente", 4: "quarante", 5: "cinquante", 6: "soixante"}


def _moins_de_100(n, final):
    """0 < n < 100.  final=True : le nombre termine l'expression (« quatre-vingts »)."""
    if n < 17:
        return _UNITES[n]
    if n < 20:
        return "dix-" + _UNITES[n - 10]
    d, u = divmod(n, 10)
    if d in _DIZAINES:
        base = _DIZAINES[d]
        if u == 0:
            return base
        if u == 1:
            return base + " et un"
        return base + "-" + _UNITES[u]
    if d == 7:                      # 70-79 : soixante + (10..19)
        if u == 1:
            return "soixante et onze"
        return "soixante-" + _moins_de_100(10 + u, final)
    # d == 8 ou 9 : quatre-vingt(s), quatre-vingt-dix...
    if d == 8:
        if u == 0:
            return "quatre-vingts" if final else "quatre-vingt"
        return "quatre-vingt-" + _UNITES[u]
    return "quatre-vingt-" + _moins_de_100(10 + u, final)   # 90-99


def _moins_de_1000(n, final):
    """0 < n < 1000.  final=True : le groupe termine l'expression (accord de
    « cent » et « vingt » : « deux cents », « quatre-vingts »)."""
    c, reste = divmod(n, 100)
    morceaux = []
    if c:
        if c == 1:
            morceaux.append("cent")
        else:
            morceaux.append(_UNITES[c] + (" cents" if (reste == 0 and final) else " cent"))
    if reste:
        morceaux.append(_moins_de_100(reste, final))
    return " ".join(morceaux)


def nombre_en_lettres(n):
    """Entier 0 <= n < 10**12 en toutes lettres."""
    if n < 0 or n >= 10 ** 12:
        raise ValueError("nombre hors limites")
    if n == 0:
        return "zéro"
    milliards, reste = divmod(n, 10 ** 9)
    millions, reste = divmod(reste, 10 ** 6)
    milliers, unites = divmod(reste, 1000)
    parts = []
    if milliards:
        parts.append(_moins_de_1000(milliards, True) + (" milliards" if milliards > 1 else " milliard"))
    if millions:
        parts.append(_moins_de_1000(millions, True) + (" millions" if millions > 1 else " million"))
    if milliers:
        # « mille » est invariable ; « un mille » n'existe pas ; « cent » et
        # « vingt » ne prennent pas de s devant « mille »
        parts.append("mille" if milliers == 1 else _moins_de_1000(milliers, False) + " mille")
    if unites:
        parts.append(_moins_de_1000(unites, True))
    return " ".join(parts)


def montant_en_lettres(n):
    """« huit cent quatre-vingt-quatorze mille dix-sept francs CFA »."""
    mot = "franc CFA" if n in (0, 1) else "francs CFA"
    return nombre_en_lettres(n) + " " + mot


def formater(n):
    """1988000 -> '1 988 000' (espace insécable, comme ENF-04)."""
    s = f"{n:,}".replace(",", " ")
    return s
