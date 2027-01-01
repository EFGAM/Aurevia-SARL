-- 05_requetes_metier.sql — EBD-13 (10 requêtes métier commentées) et EBD-09 (index justifiés par EXPLAIN)
-- Lecture seule. À exécuter après 01 → 04.

-- Q1. Chiffre d'affaires facturé par mois (HT et TTC), avoirs déduits.
SELECT to_char(d.date_emission,'YYYY-MM') AS mois,
       SUM(CASE WHEN d.type_document='FACTURE' THEN t.net_ht ELSE -t.net_ht END)   AS ca_ht,
       SUM(CASE WHEN d.type_document='FACTURE' THEN t.total_ttc ELSE -t.total_ttc END) AS ca_ttc
  FROM document d JOIN v_totaux_document t USING (id_document)
 WHERE d.type_document IN ('FACTURE','AVOIR') AND d.statut <> 'BROUILLON'
 GROUP BY 1 ORDER BY 1;

-- Q2. Chiffre d'affaires par client (factures émises).
SELECT c.code_client, c.nom_client, COUNT(*) AS nb_factures, SUM(t.total_ttc) AS ca_ttc
  FROM document d JOIN client c USING (code_client) JOIN v_totaux_document t USING (id_document)
 WHERE d.type_document = 'FACTURE' AND d.statut <> 'BROUILLON'
 GROUP BY c.code_client, c.nom_client ORDER BY ca_ttc DESC;

-- Q3. Articles les plus vendus (quantité et montant, sur les factures émises).
SELECT l.ref_article, l.libelle_ligne,
       SUM(COALESCE(l.quantite, l.nb_jours * l.nb_personnes)) AS quantite_totale, SUM(m.montant) AS montant_ht
  FROM ligne l JOIN document d USING (id_document)
  JOIN v_montant_ligne m USING (id_document, num_section, num_ligne)
 WHERE d.type_document = 'FACTURE' AND d.statut <> 'BROUILLON'
 GROUP BY l.ref_article, l.libelle_ligne ORDER BY montant_ht DESC LIMIT 10;

-- Q4. Devis à relancer : envoyés depuis plus de 15 jours, encore valides, sans réponse.
SELECT d.numero, c.nom_client, d.date_emission, d.date_emission + dv.duree_validite_jours AS valide_jusqu_au, t.total_ttc
  FROM document d JOIN devis dv USING (id_document) JOIN client c USING (code_client)
  JOIN v_totaux_document t USING (id_document)
 WHERE d.statut = 'ENVOYE' AND CURRENT_DATE - d.date_emission > 15
   AND d.date_emission + dv.duree_validite_jours >= CURRENT_DATE
 ORDER BY d.date_emission;

-- Q5. Factures impayées échues (reste à payer > 0 et échéance dépassée).
SELECT r.numero, c.nom_client, r.date_echeance, CURRENT_DATE - r.date_echeance AS jours_de_retard, r.reste_a_payer
  FROM v_reste_a_payer r JOIN client c USING (code_client)
 WHERE r.reste_a_payer > 0 AND r.date_echeance < CURRENT_DATE AND r.statut IN ('EMISE','PARTIELLE')
 ORDER BY jours_de_retard DESC;

-- Q6. Taux de transformation devis -> facture (devis émis).
SELECT COUNT(*) FILTER (WHERE d.statut <> 'BROUILLON')                          AS devis_emis,
       COUNT(f.id_document)                                                    AS devis_factures,
       ROUND(100.0 * COUNT(f.id_document) / NULLIF(COUNT(*) FILTER (WHERE d.statut <> 'BROUILLON'),0), 1) AS taux_pct
  FROM document d LEFT JOIN facture f ON f.id_devis = d.id_document
 WHERE d.type_document = 'DEVIS';

-- Q7. Encaissements par mois et par mode de paiement.
SELECT to_char(date_reglement,'YYYY-MM') AS mois, mode_paiement, COUNT(*) AS nb, SUM(montant) AS encaisse
  FROM reglement GROUP BY 1,2 ORDER BY 1,2;

-- Q8. Répartition des documents par type et par statut.
SELECT type_document, statut, COUNT(*) AS nb FROM document GROUP BY 1,2 ORDER BY 1,2;

-- Q9. Contrôle d'intégrité de la numérotation : numéros sans trou par type et année (doit renvoyer 0 ligne).
SELECT type_document, split_part(numero,'-',2) AS annee, COUNT(*) AS nb, MAX(split_part(numero,'-',3)::int) AS max_numero
  FROM document WHERE numero IS NOT NULL GROUP BY 1,2
HAVING COUNT(*) <> MAX(split_part(numero,'-',3)::int);

-- Q10. Clients sans aucun document (candidats à l'archivage).
SELECT c.code_client, c.nom_client FROM client c
 WHERE NOT EXISTS (SELECT 1 FROM document d WHERE d.code_client = c.code_client) ORDER BY 1;

-- ---------------------------------------------------------------------------
-- EBD-09 : index justifiés par une requête et son plan (comparer avec : SET enable_indexscan/bitmapscan = off)
-- ---------------------------------------------------------------------------
-- (1) ix_client_nom_lower — recherche par nom (EF-02) :
EXPLAIN SELECT code_client, nom_client FROM client WHERE lower(nom_client) LIKE 'mballa%';
-- (2) ix_doc_type_statut — liste des factures par statut / période :
EXPLAIN SELECT numero FROM document WHERE type_document = 'FACTURE' AND statut = 'PARTIELLE' ORDER BY date_emission;
-- (3) ix_doc_devis_a_expirer — index partiel utilisé par expirer_devis() (EF-09) :
EXPLAIN SELECT id_document FROM document WHERE type_document = 'DEVIS' AND statut = 'ENVOYE' AND date_emission < CURRENT_DATE - 30;
-- (4) ix_reglement_date — encaissements d'une période :
EXPLAIN SELECT SUM(montant) FROM reglement WHERE date_reglement BETWEEN '2026-11-01' AND '2026-11-30';
-- NB : sur un petit jeu de données le planificateur peut préférer un parcours séquentiel (c'est normal et plus rapide).
-- Pour montrer l'effet de l'index en soutenance : ANALYZE; SET enable_seqscan = off; puis rejouer l'EXPLAIN.
