"""AureviaFact — couche présentation (Flask).  Lancer :  python app.py   puis  http://127.0.0.1:5000/devis/nouveau"""
from flask import Flask, jsonify, redirect, render_template, request, url_for
import db
import calcul as C

app = Flask(__name__)


@app.get("/")
def accueil():
    return redirect(url_for("devis_nouveau"))


@app.get("/clients")
def clients():
    clients, _, _, _ = db.charger_reference()
    return render_template("clients.html", clients=clients)


@app.get("/devis/nouveau")
def devis_nouveau():
    clients, adresses, articles, taux = db.charger_reference()
    ref = {
        "clients": clients,
        "adresses": adresses,
        "articles": [{**a, "prix_catalogue_ht": int(a["prix_catalogue_ht"])} for a in articles],
        "taux": {"libelle": taux["libelle_taux"], "taux_c": taux["taux_c"]},
    }
    return render_template("devis_nouveau.html", ref=ref)


@app.post("/api/devis")
def api_devis():
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify(erreur="Requête invalide."), 400
    try:
        idd, tot = db.creer_devis(data)
    except db.ErreurSaisie as e:
        return jsonify(erreur=str(e)), 422
    return jsonify(id_document=idd, url=url_for("devis_voir", id_document=idd),
                   totaux={k: tot[k] for k in ("ht_brut", "remise", "net_ht", "tva", "ttc")},
                   en_lettres=C.montant_en_lettres(tot["ttc"]))


@app.post("/api/devis/<int:id_document>/emettre")
def api_emettre(id_document):
    try:
        numero = db.emettre_devis(id_document)
    except db.ErreurSaisie as e:
        return jsonify(erreur=str(e)), 422
    return jsonify(numero=numero)


@app.get("/devis/<int:id_document>")
def devis_voir(id_document):
    d = db.lire_devis(id_document)
    if d is None:
        return "Devis introuvable", 404
    t = d["totaux"]
    return render_template("devis_voir.html", d=d, t=t, f=C.formater,
                           lettres=C.montant_en_lettres(int(t["total_ttc"])))


if __name__ == "__main__":
    app.run(debug=True)
