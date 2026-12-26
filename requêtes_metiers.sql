 -- 1. Chiffre d'affaires par client (basé sur les factures émises/payées)
SELECT 
    c.code_client, 
    c.nom_client, 
    SUM(v.total_ttc) AS chiffre_affaires_total
FROM client c
JOIN v_totaux_document v ON c.code_client = v.code_client
WHERE v.type_document = 'FACTURE' AND v.statut IN ('BROUILLON', 'PAYE', 'EXPIRE', 'PARTIELLEMENT_PAYE','ACCEPTE','REFUSE','ENVOYE','EMISE', 'EN_RETARD','VALIDE')
GROUP BY c.code_client, c.nom_client
ORDER BY chiffre_affaires_total DESC;


-- 2. Chiffre d'affaires par mois
SELECT 
    TO_CHAR(date_emission, 'YYYY-MM') AS mois,
    SUM(total_ttc) AS chiffre_affaires
FROM v_totaux_document v
JOIN document d ON v.id_document = d.id_document
WHERE v.type_document = 'FACTURE' AND v.statut IN ('BROUILLON', 'PAYE', 'EXPIRE', 'PARTIELLEMENT_PAYE','ACCEPTE','REFUSE','ENVOYE','EMISE', 'EN_RETARD','VALIDE')
GROUP BY TO_CHAR(date_emission, 'YYYY-MM')
ORDER BY mois;


-- 3. Top 5 des articles les plus vendus
SELECT 
    a.ref_article, 
    a.designation, 
    SUM(l.quantite) AS quantite_totale_vendue
FROM ligne l
JOIN article a ON l.ref_article = a.ref_article
JOIN section s ON l.num_section = s.num_section
JOIN document d ON s.id_document = d.id_document
WHERE d.type_document = 'FACTURE' AND d.statut IN ('BROUILLON', 'PAYE', 'EXPIRE', 'PARTIELLEMENT_PAYE','ACCEPTE','REFUSE','ENVOYE','EMISE', 'EN_RETARD','VALIDE')
GROUP BY a.ref_article, a.designation
ORDER BY quantite_totale_vendue DESC
LIMIT 5;


-- 4. Devis à relancer (validité dépassée ou proche), client qui n'as pas donné de suite à  un devis
SELECT 
    numero, 
    code_client, 
    date_emission, 
    statut
FROM document
WHERE type_document = 'DEVIS' 
  AND statut = 'EMIS' -- ou 'BROUILLON' selon ta gestion
  AND date_emission < CURRENT_DATE - INTERVAL '15 days';


-- 5. Factures impayées dont la date d'échéance est dépassée
SELECT 
    numero, 
    code_client, 
    date_echeance, 
    reste_a_payer, 
    jours_de_retard
FROM v_factures_impayees
WHERE jours_de_retard > 0
ORDER BY jours_de_retard DESC;


-- 6. Taux de conversion des devis en facture
SELECT 
    (SELECT COUNT(*) FROM document WHERE type_document = 'DEVIS') AS total_devis,
    (SELECT COUNT(*) FROM facture WHERE id_devis IS NOT NULL) AS devis_factures,
    ROUND(
        (SELECT COUNT(*)::NUMERIC FROM facture WHERE id_devis IS NOT NULL) / 
        NULLIF((SELECT COUNT(*) FROM document WHERE type_document = 'DEVIS'), 0) * 100, 
    2) AS taux_transformation_pourcent;


-- 7. Chiffre d'affaires par famille d'articles
SELECT 
    f.libelle_famille,
    SUM(l.quantite * l.nb_jours * l.nb_personnes * l.pu_applique_ht) AS ca_ht_famille
FROM ligne l
JOIN article a ON l.ref_article = a.ref_article
JOIN famille f ON a.code_famille = f.code_famille
JOIN section s ON l.num_section = s.num_section
JOIN document d ON s.id_document = d.id_document
WHERE d.type_document = 'FACTURE' AND d.statut IN ('BROUILLON', 'PAYE', 'EXPIRE', 'PARTIELLEMENT_PAYE','ACCEPTE','REFUSE','ENVOYE','EMISE', 'EN_RETARD','VALIDE')
GROUP BY f.libelle_famille
ORDER BY ca_ht_famille DESC;

-- 8. Clients sans aucune facture
SELECT 
    c.code_client, 
    c.nom_client, 
    c.telephone
FROM client c
LEFT JOIN document d ON c.code_client = d.code_client AND d.type_document = 'FACTURE'
WHERE d.id_document IS NULL AND c.archive = FALSE;

-- 9. Total encaissé par mode de paiement
SELECT 
    mode_paiement,
    COUNT(num_reglement) AS nombre_de_reglements,
    SUM(montant) AS montant_total_encaisse
FROM reglement
GROUP BY mode_paiement
ORDER BY montant_total_encaisse DESC;

-- 10. Liste et total des avoirs
SELECT 
    d.numero AS numero_avoir,
    d.code_client,
    a.motif_avoir,
    v.total_ttc AS montant_avoir
FROM avoir a
JOIN document d ON a.id_document = d.id_document
JOIN v_totaux_document v ON d.id_document = v.id_document
ORDER BY d.date_creation DESC;