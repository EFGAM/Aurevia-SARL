-- 04_donnees_test.sql — jeu de données FICTIF (EBD-12) : 25 clients, 80 articles / 7 familles, 30 devis,
-- 18 factures + 2 avoirs, 25 règlements, 4 utilisateurs (mots de passe hachés). GÉNÉRÉ par tools/gen_04.py.
-- Mots de passe de démonstration (fictifs) : admin/Admin#2026, commercial1/Commercial#2026, comptable1/Comptable#2026, lecteur1/Lecteur#2026.
-- Rejouable après 01 → 02 → 03.

INSERT INTO entreprise (raison_sociale,sigle,forme_juridique,capital,slogan,activite,quartier,ville,boite_postale,telephone,email,site_web,niu,rccm,banque,rib,compte_mobile_money,conditions_generales,nom_signataire,qualite_signataire)
VALUES ('Aurevia Solutions SARL','AUREVIA','SARL',1000000,'L''énergie, bien installée (fictif)','Installations électriques et plomberie (fictif)','EFGAM','Rostov','BP 540',
 '+237 600 00 00 01','contact@aurevia-solutions.example','www.aurevia-solutions.example','M000000000000A (fictif)','RC/RTV/2026/B/001 (fictif)','Gemma Bank (fictive)','9998 00001 0000000000100 (fictif)','+237 600 00 00 09 (fictif)',
 'Paiement sous 30 jours à compter de la date d''émission ; pénalités de retard : 1,5 % par mois (fictif).','Gameni (fictif)','Gérante');
INSERT INTO unite VALUES ('U','Unité'),('ml','Mètre linéaire'),('m2','Mètre carré'),('RQ','Rouleau'),('FF','Forfait'),('kg','Kilogramme'),('h','Heure'),('j','Jour');
INSERT INTO taux_tva VALUES ('T1925','TVA 19,25 %',19.25,'2026-01-01');

INSERT INTO famille VALUES ('PRO','Protection'),('CAB','Câblage'),('APP','Appareillage'),('ECL','Éclairage'),('PLO','Plomberie'),('OUT','Outillage et consommables'),('MO','Main-d''œuvre');
INSERT INTO utilisateur (login,nom_utilisateur,hash_mot_de_passe,role) VALUES
('admin','Administrateur (fictif)','scrypt:32768:8:1$zf2xUjM5uThu42P4$90bce0ae57916000c7b7a70e51319d2d3cadf552516fa41f0504e02419397251379de52adaf679e26d0bcda1bd7fc1aa43151f5be3aa7038de0f15494f087e7c','ADMIN'),
('commercial1','Commercial (fictif)','scrypt:32768:8:1$m7rLumK2EUv5fSuN$d6c1380d5d2b8c988c70981cd80445fd34fbfd555f3f407fea5bc4a8532cc84a0915cfafcaafc458a0faee9df979e63f8971dae4c3055b1a710b69c2ec1f2fb2','COMMERCIAL'),
('comptable1','Comptable (fictif)','scrypt:32768:8:1$kGYxLQgvRXNAt1OR$04b10325c1037c73508c55a1ec12a8239cf9463b7cdda3d62332a739252e0a0a5754bfa7a0cb53a4a198ec3a058fd3ed0f824bb8052c15e9bb73c186e7287999','COMPTABLE'),
('lecteur1','Lecteur (fictif)','scrypt:32768:8:1$TLs8DwUJFlvanHEx$a7b9aa4ae33bbd1108fa7c88af9b08d7b763dba6a66c4f8949473bde803ed4b9f2ad71bf96a4f1930353e2d9b9cd19a099e797050d1b63c615e2fe500f155b10','LECTEUR');
INSERT INTO client (code_client,type_client,nom_client,niu_client,telephone,email) VALUES
('C001','PP','Mballa Jean (fictif)',NULL,'+237 600 01 01 00','client1@client.example'),
('C002','PP','Nguema Paul (fictif)',NULL,'+237 600 01 02 00','client2@client.example'),
('C003','PP','Tchoumi Alice (fictif)',NULL,'+237 600 01 03 00','client3@client.example'),
('C004','PP','Ndzie Rose (fictif)',NULL,'+237 600 01 04 00','client4@client.example'),
('C005','PP','Fotso Marc (fictif)',NULL,'+237 600 01 05 00','client5@client.example'),
('C006','PP','Kamga Léa (fictif)',NULL,'+237 600 01 06 00','client6@client.example'),
('C007','PP','Essomba Luc (fictif)',NULL,'+237 600 01 07 00','client7@client.example'),
('C008','PP','Biyong Anne (fictif)',NULL,'+237 600 01 08 00','client8@client.example'),
('C009','PP','Abena Pierre (fictif)',NULL,'+237 600 01 09 00','client9@client.example'),
('C010','PP','Onana Carine (fictif)',NULL,'+237 600 01 10 00','client10@client.example'),
('C011','PP','Atangana Eric (fictif)',NULL,'+237 600 01 11 00','client11@client.example'),
('C012','PP','Mvondo Sara (fictif)',NULL,'+237 600 01 12 00','client12@client.example'),
('C013','PP','Ngo Bell Marie (fictif)',NULL,'+237 600 01 13 00','client13@client.example'),
('C014','PP','Tagne Joël (fictif)',NULL,'+237 600 01 14 00','client14@client.example'),
('C015','PP','Owona Didier (fictif)',NULL,'+237 600 01 15 00','client15@client.example'),
('C016','PM','Sarl Électro-Sud (fictif)','M000000000016Z (fictif)','+237 600 02 16 00','contact16@client-entreprise.example'),
('C017','PM','Boulangerie Le Fournil (fictif)','M000000000017Z (fictif)','+237 600 02 17 00','contact17@client-entreprise.example'),
('C018','PM','Hôtel Les Palmiers (fictif)','M000000000018Z (fictif)','+237 600 02 18 00','contact18@client-entreprise.example'),
('C019','PM','Clinique Espoir (fictif)','M000000000019Z (fictif)','+237 600 02 19 00','contact19@client-entreprise.example'),
('C020','PM','Lycée Technique Nord (fictif)','M000000000020Z (fictif)','+237 600 02 20 00','contact20@client-entreprise.example'),
('C021','PM','Imprimerie Moderne (fictif)','M000000000021Z (fictif)','+237 600 02 21 00','contact21@client-entreprise.example'),
('C022','PM','Garage Auto-Plus (fictif)','M000000000022Z (fictif)','+237 600 02 22 00','contact22@client-entreprise.example'),
('C023','PM','Pharmacie Centrale (fictif)','M000000000023Z (fictif)','+237 600 02 23 00','contact23@client-entreprise.example'),
('C024','PM','Quincaillerie du Marché (fictif)','M000000000024Z (fictif)','+237 600 02 24 00','contact24@client-entreprise.example'),
('C025','PM','Brasserie du Mfoundi (fictif)','M000000000025Z (fictif)','+237 600 02 25 00','contact25@client-entreprise.example');
INSERT INTO adresse (code_client,nature_adresse,rue,quartier,ville,boite_postale)
SELECT code_client,'FACTURATION','Rue '||(100+n),'Quartier '||(n%7+1),'Rostov',NULL FROM (SELECT code_client,row_number() OVER (ORDER BY code_client) n FROM client) c;
INSERT INTO adresse (code_client,nature_adresse,rue,quartier,ville,boite_postale)
SELECT code_client,'CHANTIER','Chantier '||(n),'Zone '||(n%5+1),'Rostov',NULL FROM (SELECT code_client,row_number() OVER (ORDER BY code_client) n FROM client) c;
INSERT INTO article (ref_article,designation,nature_article,prix_catalogue_ht,code_unite,code_famille) VALUES
('ART-001','Disjoncteur DPN 16A','PRODUIT',4500,'U','PRO'),
('ART-002','Câble TH 2,5 mm2','PRODUIT',25000,'RQ','CAB'),
('ART-003','Interrupteur va-et-vient','PRODUIT',1500,'U','APP'),
('ART-004','Prise de courant 2P+T','PRODUIT',1500,'U','APP'),
('ART-005','Piquet de terre 2 m','PRODUIT',20000,'U','PRO'),
('MO-001','Saignées et passage des gaines','MO',10000,'j','MO'),
('MO-002','Pose des appareillages, câblage, mise en service','MO',12500,'j','MO'),
('ART-007','Disjoncteur DPN 10A','PRODUIT',4500,'U','PRO'),
('ART-008','Disjoncteur DPN 20A','PRODUIT',5000,'U','PRO'),
('ART-009','Disjoncteur DPN 25A','PRODUIT',5500,'U','PRO'),
('ART-010','Disjoncteur DPN 32A','PRODUIT',6000,'U','PRO'),
('ART-011','Disjoncteur DPN 40A','PRODUIT',6500,'U','PRO'),
('ART-012','Disjoncteur DPN 50A','PRODUIT',7000,'U','PRO'),
('ART-013','Disjoncteur DPN 63A','PRODUIT',7500,'U','PRO'),
('ART-014','Parafoudre type 1','PRODUIT',35000,'U','PRO'),
('ART-015','Parafoudre type 2','PRODUIT',40000,'U','PRO'),
('ART-016','Parafoudre type 3','PRODUIT',45000,'U','PRO'),
('ART-017','Câble U1000 R2V 3x1,5 mm2','PRODUIT',18000,'RQ','CAB'),
('ART-018','Câble U1000 R2V 3x2,5 mm2','PRODUIT',21000,'RQ','CAB'),
('ART-019','Câble U1000 R2V 3x4 mm2','PRODUIT',24000,'RQ','CAB'),
('ART-020','Câble U1000 R2V 3x6 mm2','PRODUIT',27000,'RQ','CAB'),
('ART-021','Câble U1000 R2V 3x10 mm2','PRODUIT',30000,'RQ','CAB'),
('ART-022','Gaine ICTA 16 mm','PRODUIT',6500,'RQ','CAB'),
('ART-023','Gaine ICTA 20 mm','PRODUIT',7000,'RQ','CAB'),
('ART-024','Gaine ICTA 25 mm','PRODUIT',7500,'RQ','CAB'),
('ART-025','Gaine ICTA 32 mm','PRODUIT',8000,'RQ','CAB'),
('ART-026','Interrupteur simple blanc','PRODUIT',1200,'U','APP'),
('ART-027','Interrupteur simple gris','PRODUIT',1300,'U','APP'),
('ART-028','Interrupteur simple anthracite','PRODUIT',1400,'U','APP'),
('ART-029','Interrupteur simple ivoire','PRODUIT',1500,'U','APP'),
('ART-030','Prise TV/RJ45 simple','PRODUIT',2500,'U','APP'),
('ART-031','Prise TV/RJ45 double','PRODUIT',2800,'U','APP'),
('ART-032','Prise TV/RJ45 cat6','PRODUIT',3100,'U','APP'),
('ART-033','Prise TV/RJ45 cat5e','PRODUIT',3400,'U','APP'),
('ART-034','Hublot LED étanche 12 W','PRODUIT',8500,'U','ECL'),
('ART-035','Hublot LED étanche 18 W','PRODUIT',9500,'U','ECL'),
('ART-036','Hublot LED étanche 24 W','PRODUIT',10500,'U','ECL'),
('ART-037','Hublot LED étanche 36 W','PRODUIT',11500,'U','ECL'),
('ART-038','Projecteur LED 30 W','PRODUIT',14000,'U','ECL'),
('ART-039','Projecteur LED 50 W','PRODUIT',17500,'U','ECL'),
('ART-040','Projecteur LED 100 W','PRODUIT',21000,'U','ECL'),
('ART-041','Projecteur LED 150 W','PRODUIT',24500,'U','ECL'),
('ART-042','Ampoule LED 5 W','PRODUIT',900,'U','ECL'),
('ART-043','Ampoule LED 9 W','PRODUIT',1050,'U','ECL'),
('ART-044','Ampoule LED 12 W','PRODUIT',1200,'U','ECL'),
('ART-045','Tuyau PVC pression Ø20','PRODUIT',3500,'ml','PLO'),
('ART-046','Tuyau PVC pression Ø25','PRODUIT',4200,'ml','PLO'),
('ART-047','Tuyau PVC pression Ø32','PRODUIT',4900,'ml','PLO'),
('ART-048','Tuyau PVC pression Ø40','PRODUIT',5600,'ml','PLO'),
('ART-049','Tuyau PVC pression Ø50','PRODUIT',6300,'ml','PLO'),
('ART-050','Tuyau PVC pression Ø63','PRODUIT',7000,'ml','PLO'),
('ART-051','Robinet d''arrêt 1/2','PRODUIT',5500,'U','PLO'),
('ART-052','Robinet d''arrêt 3/4','PRODUIT',7000,'U','PLO'),
('ART-053','Robinet d''arrêt 1','PRODUIT',8500,'U','PLO'),
('ART-054','Collier de fixation Ø16','PRODUIT',150,'U','OUT'),
('ART-055','Collier de fixation Ø20','PRODUIT',175,'U','OUT'),
('ART-056','Collier de fixation Ø25','PRODUIT',200,'U','OUT'),
('ART-057','Collier de fixation Ø32','PRODUIT',225,'U','OUT'),
('ART-058','Boîte de dérivation 80x80','PRODUIT',1800,'U','OUT'),
('ART-059','Boîte de dérivation 100x100','PRODUIT',2200,'U','OUT'),
('ART-060','Boîte de dérivation 130x130','PRODUIT',2600,'U','OUT'),
('ART-061','Ruban isolant noir','PRODUIT',700,'U','OUT'),
('ART-062','Ruban isolant rouge','PRODUIT',700,'U','OUT'),
('ART-063','Ruban isolant bleu','PRODUIT',700,'U','OUT'),
('ART-064','Ruban isolant vert','PRODUIT',700,'U','OUT'),
('SRV-003','Étude et dimensionnement de l''installation','SERVICE',9000,'FF','MO'),
('MO-004','Tirage de câbles (par jour)','MO',10500,'j','MO'),
('MO-005','Pose de tableau électrique','MO',12000,'j','MO'),
('MO-006','Pose de luminaires (par jour)','MO',13500,'j','MO'),
('SRV-007','Mise à la terre et mesures','SERVICE',15000,'FF','MO'),
('MO-008','Raccordement plomberie (par jour)','MO',16500,'j','MO'),
('SRV-009','Contrôle et réception','SERVICE',18000,'FF','MO'),
('MO-010','Dépannage électrique (par jour)','MO',19500,'j','MO'),
('ART-112','Accessoire divers modèle 12','PRODUIT',2200,'U','OUT'),
('ART-113','Accessoire divers modèle 13','PRODUIT',2300,'U','OUT'),
('ART-114','Accessoire divers modèle 14','PRODUIT',2400,'U','OUT'),
('ART-115','Accessoire divers modèle 15','PRODUIT',2500,'U','OUT'),
('ART-116','Accessoire divers modèle 16','PRODUIT',2600,'U','OUT'),
('ART-117','Accessoire divers modèle 17','PRODUIT',2700,'U','OUT'),
('ART-118','Accessoire divers modèle 18','PRODUIT',2800,'U','OUT');
-- ---------------------------------------------------------------------------
-- Documents de test. Les déclencheurs d'immuabilité sont suspendus le temps du chargement (superutilisateur),
-- puis réactivés. Les documents émis reçoivent directement leur numéro (puis le compteur est recalé, § final).
-- ---------------------------------------------------------------------------
ALTER TABLE document DISABLE TRIGGER trg_document_immuable;
ALTER TABLE ligne    DISABLE TRIGGER trg_ligne_immuable;
ALTER TABLE section  DISABLE TRIGGER trg_section_immuable;

DO $$
DECLARE
    u_com INTEGER := (SELECT id_utilisateur FROM utilisateur WHERE login = 'commercial1');
    u_cpt INTEGER := (SELECT id_utilisateur FROM utilisateur WHERE login = 'comptable1');
    prod  TEXT[]  := ARRAY(SELECT ref_article FROM article WHERE nature_article = 'PRODUIT' ORDER BY ref_article);
    mo    TEXT[]  := ARRAY(SELECT ref_article FROM article WHERE nature_article = 'MO' ORDER BY ref_article);
    np INTEGER := array_length(prod,1);  nm INTEGER := array_length(mo,1);
    i INTEGER; k INTEGER; f INTEGER := 0; a INTEGER := 0;
    v_cli VARCHAR; v_adr INTEGER; v_adr2 INTEGER; v_d DATE; v_id INTEGER; v_st VARCHAR; v_dur INTEGER;
    v_tr NUMERIC; v_mr NUMERIC; v_exo BOOLEAN; v_ref TEXT; v_idf INTEGER; v_ttc NUMERIC; v_idv INTEGER;
    ids_acc INTEGER[] := '{}'; dates_acc DATE[] := '{}'; ids_fac INTEGER[] := '{}';
BEGIN
  FOR i IN 1..30 LOOP
    v_cli := (SELECT code_client FROM client ORDER BY code_client OFFSET ((i*7) % 25) LIMIT 1);
    v_adr  := (SELECT min(id_adresse) FROM adresse WHERE code_client = v_cli AND nature_adresse = 'FACTURATION');
    v_adr2 := (SELECT min(id_adresse) FROM adresse WHERE code_client = v_cli AND nature_adresse = 'CHANTIER');
    v_d := DATE '2026-09-01' + 3*i;
    v_tr := NULL; v_mr := NULL; v_exo := FALSE; v_dur := 30;
    IF i = 1 THEN v_tr := 2;                                   -- CT-01 : remise 2 %
    ELSIF i % 4 = 0 THEN v_tr := 5;
    ELSIF i % 5 = 0 THEN v_mr := 10000; END IF;
    IF i = 13 THEN v_exo := TRUE; END IF;
    IF i > 26 THEN v_st := 'BROUILLON';
    ELSIF i % 3 <> 0 THEN v_st := 'ACCEPTE';
    ELSIF i % 9 = 3 THEN v_st := 'ENVOYE'; v_dur := 120;
    ELSIF i % 9 = 6 THEN v_st := 'REFUSE';
    ELSE v_st := 'EXPIRE'; END IF;

    INSERT INTO document (type_document, numero, date_creation, date_emission, statut, taux_remise, montant_remise,
                          exonere, motif_exoneration, code_client, id_adresse_facturation, id_adresse_execution,
                          code_taux, id_utilisateur)
    VALUES ('DEVIS', CASE WHEN i <= 26 THEN 'DEV-2026-' || LPAD(i::TEXT,4,'0') END, v_d,
            CASE WHEN i <= 26 THEN v_d END, v_st, v_tr, v_mr, v_exo,
            CASE WHEN v_exo THEN 'Exonération (fictif)' END, v_cli, v_adr, v_adr2, 'T1925', u_com)
    RETURNING id_document INTO v_id;
    INSERT INTO devis (id_document, duree_validite_jours) VALUES (v_id, v_dur);
    INSERT INTO section VALUES (v_id, 1, 'I – Fournitures'), (v_id, 2, 'II – Main-d''œuvre');

    IF i = 1 THEN   -- ===== CT-01 : devis de référence du cahier (total attendu 894 017) =====
      INSERT INTO ligne (id_document,num_section,num_ligne,libelle_ligne,quantite,nb_jours,nb_personnes,pu_applique_ht,ref_article)
      SELECT v_id, s, n, ar.designation, q, j, p, ar.prix_catalogue_ht, ar.ref_article
        FROM (VALUES (1,1,'ART-001',13,NULL,NULL),(1,2,'ART-002',9,NULL,NULL),(1,3,'ART-003',23,NULL,NULL),
                     (1,4,'ART-004',28,NULL,NULL),(1,5,'ART-005',4,NULL,NULL),
                     (2,1,'MO-001',NULL,5,3),(2,2,'MO-002',NULL,7,2)) t(s,n,r,q,j,p)
        JOIN article ar ON ar.ref_article = t.r;
    ELSE
      FOR k IN 1..3 LOOP
        v_ref := prod[1 + ((i*3 + k*7) % np)];
        INSERT INTO ligne (id_document,num_section,num_ligne,libelle_ligne,quantite,pu_applique_ht,ref_article)
        SELECT v_id, 1, k, designation, 1 + ((i+k) % 9) + CASE WHEN (i+k) % 4 = 0 THEN 0.5 ELSE 0 END,
               prix_catalogue_ht, ref_article FROM article WHERE ref_article = v_ref;
      END LOOP;
      FOR k IN 1..(1 + i % 2) LOOP
        v_ref := mo[1 + ((i + k) % nm)];
        INSERT INTO ligne (id_document,num_section,num_ligne,libelle_ligne,nb_jours,nb_personnes,pu_applique_ht,ref_article)
        SELECT v_id, 2, k, designation, 1 + (i % 5), 1 + (i % 3), prix_catalogue_ht, ref_article
          FROM article WHERE ref_article = v_ref;
      END LOOP;
    END IF;
    IF v_st = 'ACCEPTE' THEN ids_acc := ids_acc || v_id; dates_acc := dates_acc || v_d; END IF;
  END LOOP;

  -- ===== 18 factures (une par devis accepté) =====
  FOR f IN 1..array_length(ids_acc,1) LOOP
    v_idv := ids_acc[f]; v_d := dates_acc[f] + 10;
    INSERT INTO document (type_document, numero, date_creation, date_emission, statut, taux_remise, montant_remise,
                          exonere, motif_exoneration, code_client, id_adresse_facturation, id_adresse_execution,
                          code_taux, id_utilisateur)
    SELECT 'FACTURE', 'FAC-2026-' || LPAD(f::TEXT,4,'0'), v_d, v_d, 'EMISE', taux_remise, montant_remise,
           exonere, motif_exoneration, code_client, id_adresse_facturation, id_adresse_execution, code_taux, u_cpt
      FROM document WHERE id_document = v_idv RETURNING id_document INTO v_idf;
    INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (v_idf, v_d + 30, v_idv);
    PERFORM copier_contenu_document(v_idv, v_idf);
    ids_fac := ids_fac || v_idf;
  END LOOP;

  -- ===== 25 règlements (le déclencheur RG-18 contrôle le plafond et fixe PARTIELLE / PAYEE) =====
  FOR f IN 1..18 LOOP
    v_idf := ids_fac[f];
    SELECT total_ttc INTO v_ttc FROM v_totaux_document WHERE id_document = v_idf;
    v_d := (SELECT date_emission FROM document WHERE id_document = v_idf);
    IF f <= 4 THEN
      INSERT INTO reglement VALUES (v_idf,1,v_d+5, FLOOR(v_ttc/2),'VIREMENT','VIR-TEST-'||f||'-1');
      INSERT INTO reglement VALUES (v_idf,2,v_d+12, v_ttc - FLOOR(v_ttc/2),'MOBILE_MONEY','MM-TEST-'||f||'-2');
    ELSIF f <= 10 THEN
      INSERT INTO reglement VALUES (v_idf,1,v_d+7, v_ttc, CASE WHEN f % 2 = 0 THEN 'CHEQUE' ELSE 'ESPECES' END, NULL);
    ELSIF f <= 15 THEN
      INSERT INTO reglement VALUES (v_idf,1,v_d+9, FLOOR(v_ttc*0.4),'VIREMENT','VIR-TEST-'||f);
    ELSE
      INSERT INTO reglement VALUES (v_idf,1,v_d+6, FLOOR(v_ttc*0.3),'MOBILE_MONEY','MM-TEST-'||f||'-1');
      INSERT INTO reglement VALUES (v_idf,2,v_d+14, FLOOR(v_ttc*0.2),'ESPECES',NULL);
    END IF;
  END LOOP;

  -- ===== 2 avoirs (sur les factures 16 et 17, émis) =====
  FOR a IN 1..2 LOOP
    v_idf := ids_fac[15 + a];
    v_d := (SELECT date_emission FROM document WHERE id_document = v_idf) + 20;
    INSERT INTO document (type_document, numero, date_creation, date_emission, statut, code_client,
                          id_adresse_facturation, id_adresse_execution, code_taux, id_utilisateur)
    SELECT 'AVOIR', 'AV-2026-' || LPAD(a::TEXT,4,'0'), v_d, v_d, 'EMISE', code_client,
           id_adresse_facturation, id_adresse_execution, code_taux, u_cpt
      FROM document WHERE id_document = v_idf RETURNING id_document INTO v_id;
    INSERT INTO avoir (id_document, motif_avoir, id_facture) VALUES (v_id, 'Remise commerciale accordée (fictif)', v_idf);
    INSERT INTO section VALUES (v_id, 1, 'Avoir');
    INSERT INTO ligne (id_document,num_section,num_ligne,libelle_ligne,quantite,pu_applique_ht,ref_article)
    SELECT v_id, 1, 1, designation, 1, 5000 * a, ref_article FROM article WHERE ref_article = prod[1];
  END LOOP;

  INSERT INTO journal (action, table_cible, id_cible, detail, id_utilisateur)
  VALUES ('CHARGEMENT_TEST','document',NULL,'Jeu de données fictif EBD-12 chargé', u_cpt);
END $$;

ALTER TABLE document ENABLE TRIGGER trg_document_immuable;
ALTER TABLE ligne    ENABLE TRIGGER trg_ligne_immuable;
ALTER TABLE section  ENABLE TRIGGER trg_section_immuable;

-- ---------------------------------------------------------------------------
-- RECALAGE DU COMPTEUR (consigne du retour R4) : le compteur reprend, par type et par année, le plus grand
-- numéro réellement attribué. La prochaine émission donne donc max + 1, sans trou ni doublon.
-- ---------------------------------------------------------------------------
INSERT INTO compteur (type_document, annee, derniere_valeur)
SELECT type_document, split_part(numero,'-',2)::int, MAX(split_part(numero,'-',3)::int)
  FROM document WHERE numero IS NOT NULL
 GROUP BY type_document, split_part(numero,'-',2)::int
ON CONFLICT (type_document, annee) DO UPDATE SET derniere_valeur = EXCLUDED.derniere_valeur;
