CREATE OR REPLACE VIEW v_totaux_document AS
WITH lignes_doc AS (
    SELECT
        d.id_document,
        COALESCE(
            SUM(
                FLOOR(
                    (l.quantite * l.nb_jours * l.nb_personnes * l.pu_applique_ht) + 0.5
                )
            ),
            0
        )::NUMERIC(14, 0) AS total_ht_brut
    FROM document d
    LEFT JOIN section s ON d.id_document = s.id_document
    LEFT JOIN ligne l ON s.num_section = l.num_section
    GROUP BY d.id_document
),
calculs AS (
    SELECT
        d.id_document,
        d.numero,
        d.type_document,
        d.statut,
        d.code_client,
        ld.total_ht_brut,
        CASE
            WHEN d.montant_remise > 0 THEN d.montant_remise
            WHEN d.taux_remise > 0 THEN FLOOR((ld.total_ht_brut * d.taux_remise / 100.0) + 0.5)::NUMERIC(14, 0)
            ELSE 0::NUMERIC(14, 0)
        END AS montant_remise,
        CASE
            WHEN d.exonere = TRUE THEN 0::NUMERIC(5, 2)
            ELSE t.taux
        END AS taux_tva
    FROM document d
    JOIN lignes_doc ld ON d.id_document = ld.id_document
    JOIN taux_tva t ON d.code_taux = t.code_taux
)
SELECT
    id_document,
    numero,
    type_document,
    statut,
    code_client,
    total_ht_brut,
    montant_remise,
    GREATEST(0::NUMERIC(14, 0), total_ht_brut - montant_remise) AS total_ht_net,
    taux_tva,
    FLOOR(
        (GREATEST(0::NUMERIC(14, 0), total_ht_brut - montant_remise) * (taux_tva / 100.0)) + 0.5
    )::NUMERIC(14, 0) AS montant_tva,
    (
        GREATEST(0::NUMERIC(14, 0), total_ht_brut - montant_remise)
        + FLOOR(
            (GREATEST(0::NUMERIC(14, 0), total_ht_brut - montant_remise) * (taux_tva / 100.0)) + 0.5
        )::NUMERIC(14, 0)
    )::NUMERIC(14, 0) AS total_ttc
FROM calculs;

CREATE OR REPLACE VIEW v_reste_a_payer AS
SELECT
    v.id_document,
    v.numero,
    v.code_client,
    v.total_ttc,
    COALESCE(SUM(r.montant), 0)::NUMERIC(14, 0) AS total_regle,
    GREATEST(0::NUMERIC(14, 0), v.total_ttc - COALESCE(SUM(r.montant), 0))::NUMERIC(14, 0) AS reste_a_payer
FROM v_totaux_document v
JOIN facture f ON v.id_document = f.id_document
LEFT JOIN reglement r ON f.id_document = r.id_facture
WHERE v.type_document = 'FACTURE'
  AND v.statut NOT IN ('BROUILLON', 'ANNULEE_PAR_AVOIR')
GROUP BY
    v.id_document, v.numero, v.code_client, v.total_ttc;

CREATE OR REPLACE VIEW v_factures_impayees AS
SELECT
    p.id_document,
    p.numero,
    p.code_client,
    f.date_echeance,
    p.total_ttc,
    p.total_regle,
    p.reste_a_payer,
    GREATEST(0, (CURRENT_DATE - f.date_echeance)) AS jours_de_retard,
    (f.date_echeance < CURRENT_DATE) AS est_echue
FROM v_reste_a_payer p
JOIN facture f ON p.id_document = f.id_document
WHERE p.reste_a_payer > 0[cite: 8, 16];