-- recette_sql.sql — CT-01, CT-03, CT-04, CT-05 + contrôles complémentaires : le SGBD doit REFUSER, par la BONNE contrainte.
-- Tout est annulé (ROLLBACK) : aucune donnée ne reste. Affiche SQLSTATE + nom de la contrainte/déclencheur.
-- Prérequis : 01 → 06 exécutés (rôle app_factures présent).
BEGIN;
CREATE TEMP TABLE resultat (ordre SERIAL, test TEXT, attendu TEXT, obtenu TEXT, verdict TEXT) ON COMMIT DROP;
GRANT ALL ON resultat TO PUBLIC;  GRANT ALL ON SEQUENCE resultat_ordre_seq TO PUBLIC;

-- exécute p_sql, attend un rejet (sqlstate p_etat, et contrainte p_cont si renseignée ; sinon p_msg dans le message)
CREATE FUNCTION pg_temp.refus(p_test TEXT, p_sql TEXT, p_etat TEXT, p_cont TEXT, p_msg TEXT DEFAULT NULL, p_role TEXT DEFAULT NULL)
RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE v_etat TEXT := 'ACCEPTÉ (anomalie)'; v_cont TEXT; v_m TEXT := ''; ok BOOLEAN;
BEGIN
  BEGIN
    IF p_role IS NOT NULL THEN EXECUTE 'SET LOCAL ROLE ' || p_role; END IF;
    EXECUTE p_sql;
    RESET ROLE;
    RAISE EXCEPTION USING ERRCODE = 'XX999', MESSAGE = 'pas de rejet';
  EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_cont = CONSTRAINT_NAME, v_m = MESSAGE_TEXT;
    v_etat := SQLSTATE;
  END;
  RESET ROLE;
  ok := v_etat = p_etat AND (p_cont IS NULL OR v_cont = p_cont) AND (p_msg IS NULL OR v_m LIKE '%' || p_msg || '%');
  INSERT INTO resultat (test, attendu, obtenu, verdict) VALUES
    (p_test, p_etat || ' ' || COALESCE(p_cont, p_msg, ''), v_etat || ' ' || COALESCE(NULLIF(v_cont,''), left(v_m, 60), ''),
     CASE WHEN ok THEN 'OK' ELSE 'ÉCHEC' END);
END $$;

-- CT-01 : totaux du devis de référence (DEV-2026-0001) lus dans la vue
INSERT INTO resultat (test, attendu, obtenu, verdict)
SELECT 'CT-01 totaux DEV-2026-0001', '765000/15300/749700/144317/894017',
       total_ht_brut||'/'||remise||'/'||net_ht||'/'||tva||'/'||total_ttc,
       CASE WHEN (total_ht_brut,remise,net_ht,tva,total_ttc) = (765000,15300,749700,144317,894017) THEN 'OK' ELSE 'ÉCHEC' END
  FROM v_totaux_document WHERE numero = 'DEV-2026-0001';

DO $tests$ BEGIN
PERFORM pg_temp.refus('CT-03a prix 0',
  $q$INSERT INTO article VALUES ('ART-T-01','Article test prix zéro','PRODUIT',0,'U','PRO')$q$, '23514','ck_article_prix');
PERFORM pg_temp.refus('CT-03b quantité -2',
  $q$INSERT INTO ligne (id_document,num_section,num_ligne,libelle_ligne,quantite,pu_applique_ht,ref_article)
     VALUES (1,1,99,'test',-2,4500,'ART-001')$q$, '23514','ck_ligne_quantite_ou_mo');
PERFORM pg_temp.refus('CT-04 désignation en double',
  $q$INSERT INTO article VALUES ('ART-T-02','Disjoncteur DPN 16A','PRODUIT',5000,'U','PRO')$q$, '23505','uq_article_designation');

-- CT-05 : facture émise (FAC-2026-0001) : modifier / supprimer une ligne, modifier le document
PERFORM pg_temp.refus('CT-05a modifier le montant d''une ligne émise',
  $q$UPDATE ligne SET pu_applique_ht = 1 WHERE id_document = (SELECT id_document FROM document WHERE numero='FAC-2026-0001')$q$,
  'P0001', NULL, 'immuables');
PERFORM pg_temp.refus('CT-05b supprimer une ligne émise',
  $q$DELETE FROM ligne WHERE id_document = (SELECT id_document FROM document WHERE numero='FAC-2026-0001')$q$,
  'P0001', NULL, 'immuables');
PERFORM pg_temp.refus('CT-05c modifier le client d''une facture émise',
  $q$UPDATE document SET code_client = 'C002' WHERE numero='FAC-2026-0001'$q$, 'P0001', NULL, 'modification interdite');
PERFORM pg_temp.refus('CT-05d supprimer une facture émise',
  $q$DELETE FROM document WHERE numero='FAC-2026-0001'$q$, 'P0001', NULL, 'suppression interdite');

-- Contrôles complémentaires (retour R4 + règles de gestion)
PERFORM pg_temp.refus('RG remise % ET montant',
  $q$UPDATE document SET taux_remise = 5, montant_remise = 1000 WHERE numero='DEV-2026-0001'$q$, '23514','ck_document_remise_exclusive');
PERFORM pg_temp.refus('RG ligne quantité ET jours',
  $q$INSERT INTO ligne (id_document,num_section,num_ligne,libelle_ligne,quantite,nb_jours,nb_personnes,pu_applique_ht,ref_article)
     VALUES (1,1,98,'test',1,2,2,4500,'ART-001')$q$, '23514','ck_ligne_quantite_ou_mo');
PERFORM pg_temp.refus('RG-14 format de numéro',
  $q$UPDATE document SET numero = 'DEV-26-1' WHERE numero='DEV-2026-0002'$q$, '23514','ck_doc_numero');
PERFORM pg_temp.refus('RG-14 numéro en double',
  $q$UPDATE document SET numero = 'DEV-2026-0001' WHERE numero='DEV-2026-0002'$q$, '23505','uq_doc_numero');
PERFORM pg_temp.refus('RG-18 règlement > TTC',
  $q$INSERT INTO reglement VALUES ((SELECT id_document FROM document WHERE numero='FAC-2026-0011'),9,CURRENT_DATE,99999999,'ESPECES',NULL)$q$,
  'P0001', NULL, 'RG-18');
PERFORM pg_temp.refus('EF-12 règlement sur facture payée',
  $q$INSERT INTO reglement VALUES ((SELECT id_document FROM document WHERE numero='FAC-2026-0005'),9,CURRENT_DATE,1,'ESPECES',NULL)$q$,
  'P0001', NULL, 'Règlement refusé');
PERFORM pg_temp.refus('RG-5 unité hors liste',
  $q$INSERT INTO unite VALUES ('xx','Inconnue')$q$, '23514','ck_unite_liste');
PERFORM pg_temp.refus('EBD-10 app_factures ne modifie pas compteur',
  $q$UPDATE compteur SET derniere_valeur = 0$q$, '42501', NULL, NULL, 'app_factures');
PERFORM pg_temp.refus('EBD-10 app_factures ne supprime pas un document',
  $q$DELETE FROM document WHERE statut = 'BROUILLON'$q$, '42501', NULL, NULL, 'app_factures');
PERFORM pg_temp.refus('EBD-10 app_factures ne crée pas de table',
  $q$CREATE TABLE pirate (x INT)$q$, '42501', NULL, NULL, 'app_factures');
PERFORM pg_temp.refus('EBD-10 af_lecture n''écrit pas',
  $q$INSERT INTO client (code_client,type_client,nom_client) VALUES ('Z','PP','Z')$q$, '42501', NULL, NULL, 'af_lecture');

END $tests$;

SELECT ordre, test, attendu, obtenu, verdict FROM resultat ORDER BY ordre;
SELECT CASE WHEN COUNT(*) FILTER (WHERE verdict <> 'OK') = 0 THEN 'TOUS LES TESTS SQL : OK (' || COUNT(*) || ')'
            ELSE 'ÉCHECS : ' || COUNT(*) FILTER (WHERE verdict <> 'OK') END AS bilan FROM resultat;
ROLLBACK;
