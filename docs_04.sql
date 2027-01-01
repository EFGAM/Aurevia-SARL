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
