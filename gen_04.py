"""Génère sql/04_donnees_test.sql (jeu fictif EBD-12 + CT-01 + hashes réels). Usage : python tools/gen_04.py"""
from werkzeug.security import generate_password_hash as H
USERS = [("admin","Administrateur (fictif)","Admin#2026","ADMIN"),
         ("commercial1","Commercial (fictif)","Commercial#2026","COMMERCIAL"),
         ("comptable1","Comptable (fictif)","Comptable#2026","COMPTABLE"),
         ("lecteur1","Lecteur (fictif)","Lecteur#2026","LECTEUR")]
FAM = [("PRO","Protection"),("CAB","Câblage"),("APP","Appareillage"),("ECL","Éclairage"),
       ("PLO","Plomberie"),("OUT","Outillage et consommables"),("MO","Main-d''œuvre")]
ART = [  # ref, désignation, nature, prix, unité, famille
("ART-001","Disjoncteur DPN 16A","PRODUIT",4500,"U","PRO"),
("ART-002","Câble TH 2,5 mm2","PRODUIT",25000,"RQ","CAB"),
("ART-003","Interrupteur va-et-vient","PRODUIT",1500,"U","APP"),
("ART-004","Prise de courant 2P+T","PRODUIT",1500,"U","APP"),
("ART-005","Piquet de terre 2 m","PRODUIT",20000,"U","PRO"),
("MO-001","Saignées et passage des gaines","MO",10000,"j","MO"),
("MO-002","Pose des appareillages, câblage, mise en service","MO",12500,"j","MO")]
extra_p = [("PRO","Disjoncteur DPN {}A",["10","20","25","32","40","50","63"],4500,500,"U"),
 ("PRO","Parafoudre type {}",["1","2","3"],35000,5000,"U"),
 ("CAB","Câble U1000 R2V {} mm2",["3x1,5","3x2,5","3x4","3x6","3x10"],18000,3000,"RQ"),
 ("CAB","Gaine ICTA {} mm",["16","20","25","32"],6500,500,"RQ"),
 ("APP","Interrupteur simple {}",["blanc","gris","anthracite","ivoire"],1200,100,"U"),
 ("APP","Prise TV/RJ45 {}",["simple","double","cat6","cat5e"],2500,300,"U"),
 ("ECL","Hublot LED étanche {} W",["12","18","24","36"],8500,1000,"U"),
 ("ECL","Projecteur LED {} W",["30","50","100","150"],14000,3500,"U"),
 ("ECL","Ampoule LED {} W",["5","9","12"],900,150,"U"),
 ("PLO","Tuyau PVC pression Ø{}",["20","25","32","40","50","63"],3500,700,"ml"),
 ("PLO","Robinet d''arrêt {}",["1/2","3/4","1"],5500,1500,"U"),
 ("OUT","Collier de fixation Ø{}",["16","20","25","32"],150,25,"U"),
 ("OUT","Boîte de dérivation {}",["80x80","100x100","130x130"],1800,400,"U"),
 ("OUT","Ruban isolant {}",["noir","rouge","bleu","vert"],700,0,"U")]
for fam,fmt,vals,p0,step,u in extra_p:
    for k,v in enumerate(vals):
        ART.append((None,fmt.format(v),"PRODUIT",p0+step*k,u,fam))
# 5 + 60 produits ; compléter à 80 : 15 MO/service
sv = ["Étude et dimensionnement de l''installation","Tirage de câbles (par jour)","Pose de tableau électrique",
      "Pose de luminaires (par jour)","Mise à la terre et mesures","Raccordement plomberie (par jour)",
      "Contrôle et réception","Dépannage électrique (par jour)"]
n=0
rows=[]; i=6
for r in ART:
    if r[0] is None:
        i+=1; rows.append((f"ART-{i:03d}",)+r[1:])
    else: rows.append(r)
ART=rows
k=3
for j,s in enumerate(sv):
    nat = "SERVICE" if j in (0,4,6) else "MO"
    ART.append((f"MO-{k:03d}" if nat=="MO" else f"SRV-{k:03d}", s, nat, 9000+1500*j, "FF" if nat=="SERVICE" else "j", "MO")); k+=1
# compléter à 80
while len(ART)<80:
    k+=1; ART.append((f"ART-{k+100:03d}",f"Accessoire divers modèle {k}","PRODUIT",1000+100*k,"U","OUT"))
assert len(ART)==80 and len({a[1] for a in ART})==80 and len({a[0] for a in ART})==80, (len(ART))
cl=[]
noms=["Mballa Jean","Nguema Paul","Tchoumi Alice","Ndzie Rose","Fotso Marc","Kamga Léa","Essomba Luc","Biyong Anne","Abena Pierre","Onana Carine",
"Atangana Eric","Mvondo Sara","Ngo Bell Marie","Tagne Joël","Owona Didier"]
for i,n in enumerate(noms,1): cl.append((f"C{i:03d}","PP",n+" (fictif)",None,f"+237 600 01 {i:02d} 00",f"client{i}@client.example"))
for i,n in enumerate(["Sarl Électro-Sud","Boulangerie Le Fournil","Hôtel Les Palmiers","Clinique Espoir","Lycée Technique Nord","Imprimerie Moderne","Garage Auto-Plus","Pharmacie Centrale","Quincaillerie du Marché","Brasserie du Mfoundi"],16):
    cl.append((f"C{i:03d}","PM",n+" (fictif)",f"M0000000{i:05d}Z (fictif)",f"+237 600 02 {i:02d} 00",f"contact{i}@client-entreprise.example"))
L=[]
L.append("-- 04_donnees_test.sql — jeu de données FICTIF (EBD-12) : 25 clients, 80 articles / 7 familles, 30 devis,\n-- 18 factures + 2 avoirs, 25 règlements, 4 utilisateurs (mots de passe hachés). GÉNÉRÉ par tools/gen_04.py.\n-- Mots de passe de démonstration (fictifs) : admin/Admin#2026, commercial1/Commercial#2026, comptable1/Comptable#2026, lecteur1/Lecteur#2026.\n-- Rejouable après 01 → 02 → 03.\n")
L.append("""INSERT INTO entreprise (raison_sociale,sigle,forme_juridique,capital,slogan,activite,quartier,ville,boite_postale,telephone,email,site_web,niu,rccm,banque,rib,compte_mobile_money,conditions_generales,nom_signataire,qualite_signataire)
VALUES ('Aurevia Solutions SARL','AUREVIA','SARL',1000000,'L''énergie, bien installée (fictif)','Installations électriques et plomberie (fictif)','EFGAM','Rostov','BP 540',
 '+237 600 00 00 01','contact@aurevia-solutions.example','www.aurevia-solutions.example','M000000000000A (fictif)','RC/RTV/2026/B/001 (fictif)','Gemma Bank (fictive)','9998 00001 0000000000100 (fictif)','+237 600 00 00 09 (fictif)',
 'Paiement sous 30 jours à compter de la date d''émission ; pénalités de retard : 1,5 % par mois (fictif).','Gameni (fictif)','Gérante');
INSERT INTO unite VALUES ('U','Unité'),('ml','Mètre linéaire'),('m2','Mètre carré'),('RQ','Rouleau'),('FF','Forfait'),('kg','Kilogramme'),('h','Heure'),('j','Jour');
INSERT INTO taux_tva VALUES ('T1925','TVA 19,25 %',19.25,'2026-01-01');
""")
L.append("INSERT INTO famille VALUES "+",".join(f"('{a}','{b}')" for a,b in FAM)+";")
L.append("INSERT INTO utilisateur (login,nom_utilisateur,hash_mot_de_passe,role) VALUES\n"+",\n".join(f"('{l}','{n}','{H(p)}','{r}')" for l,n,p,r in USERS)+";")
L.append("INSERT INTO client (code_client,type_client,nom_client,niu_client,telephone,email) VALUES\n"+",\n".join(
  "('%s','%s','%s',%s,'%s','%s')"%(c[0],c[1],c[2].replace("'","''"),("'%s'"%c[3] if c[3] else "NULL"),c[4],c[5]) for c in cl)+";")
L.append("INSERT INTO adresse (code_client,nature_adresse,rue,quartier,ville,boite_postale)\nSELECT code_client,'FACTURATION','Rue '||(100+n),'Quartier '||(n%7+1),'Rostov',NULL FROM (SELECT code_client,row_number() OVER (ORDER BY code_client) n FROM client) c;")
L.append("INSERT INTO adresse (code_client,nature_adresse,rue,quartier,ville,boite_postale)\nSELECT code_client,'CHANTIER','Chantier '||(n),'Zone '||(n%5+1),'Rostov',NULL FROM (SELECT code_client,row_number() OVER (ORDER BY code_client) n FROM client) c;")
L.append("INSERT INTO article (ref_article,designation,nature_article,prix_catalogue_ht,code_unite,code_famille) VALUES\n"+",\n".join(
  "('%s','%s','%s',%d,'%s','%s')"%a for a in ART)+";")
L.append(open('/home/claude/v5/tools/docs_04.sql',encoding='utf-8').read())
open('/home/claude/v5/sql/04_donnees_test.sql','w',encoding='utf-8').write("\n".join(L))
print(len(ART),"articles")
