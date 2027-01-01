-- 03_vues_fonctions.sql — vues de calcul (EBD-07) et fonctions stockées (EBD-05, EBD-08)
-- Rejouable : les vues sont supprimées puis recréées (CREATE OR REPLACE ne peut pas changer les types).
-- RÈGLE D'OR (EBD-03) : les totaux officiels viennent de v_totaux_document ; l'application ne fait que
-- les AFFICHER (l'aperçu en direct du navigateur est comparé à cette vue, jamais l'inverse).
-- Après un rejeu de ce script, rejouer 06_roles.sql (les GRANT sur les vues sont perdus au DROP VIEW).

DROP VIEW IF EXISTS v_reste_a_payer;
DROP VIEW IF EXISTS v_totaux_document;
DROP VIEW IF EXISTS v_sous_total_section;
DROP VIEW IF EXISTS v_montant_ligne;

-- Montant d'une ligne : fourniture = q × PU ; main-d'œuvre = jours × personnes × prix journalier ; arrondi à l'unité.
CREATE VIEW v_montant_ligne AS
SELECT l.id_document, l.num_section, l.num_ligne,
       ROUND(CASE WHEN l.quantite IS NOT NULL
                  THEN l.quantite * l.pu_applique_ht
                  ELSE l.nb_jours * l.nb_personnes * l.pu_applique_ht END)::NUMERIC(14,0) AS montant
FROM ligne l;

CREATE VIEW v_sous_total_section AS
SELECT s.id_document, s.num_section, s.titre_section,
       COALESCE(SUM(m.montant), 0)::NUMERIC(14,0) AS sous_total
FROM section s
LEFT JOIN v_montant_ligne m USING (id_document, num_section)
GROUP BY s.id_document, s.num_section, s.titre_section;

-- Totaux d'un document : HT brut, remise, net HT, TVA, TTC (cahier §8). Types NUMERIC(14,0) : pas de « 765000.0000 ».
CREATE VIEW v_totaux_document AS
WITH brut AS (
    SELECT d.id_document,
           COALESCE((SELECT SUM(st.sous_total) FROM v_sous_total_section st
                      WHERE st.id_document = d.id_document), 0) AS ht_brut
    FROM document d
), remise AS (
    SELECT d.id_document, b.ht_brut,
           CASE WHEN d.taux_remise   IS NOT NULL THEN ROUND(b.ht_brut * d.taux_remise / 100)
                WHEN d.montant_remise IS NOT NULL THEN d.montant_remise
                ELSE 0 END AS remise
    FROM document d JOIN brut b USING (id_document)
)
SELECT d.id_document, d.type_document, d.numero,
       r.ht_brut::NUMERIC(14,0)                AS total_ht_brut,
       r.remise::NUMERIC(14,0)                 AS remise,
       (r.ht_brut - r.remise)::NUMERIC(14,0)   AS net_ht,
       (CASE WHEN d.exonere THEN 0 ELSE ROUND((r.ht_brut - r.remise) * t.taux / 100) END)::NUMERIC(14,0) AS tva,
       ((r.ht_brut - r.remise)
         + CASE WHEN d.exonere THEN 0 ELSE ROUND((r.ht_brut - r.remise) * t.taux / 100) END)::NUMERIC(14,0) AS total_ttc
FROM document d
JOIN remise   r USING (id_document)
JOIN taux_tva t ON t.code_taux = d.code_taux;

-- Reste à payer d'une facture (EF-12) = TTC − avoirs émis − règlements.
CREATE VIEW v_reste_a_payer AS
SELECT f.id_document, d.numero, d.code_client, d.statut, d.date_emission, f.date_echeance,
       t.total_ttc,
       COALESCE(av.montant, 0)::NUMERIC(14,0)  AS total_avoirs,
       COALESCE(rg.montant, 0)::NUMERIC(14,0)  AS total_regle,
       (t.total_ttc - COALESCE(av.montant, 0) - COALESCE(rg.montant, 0))::NUMERIC(14,0) AS reste_a_payer
FROM facture f
JOIN document d ON d.id_document = f.id_document
JOIN v_totaux_document t ON t.id_document = f.id_document
LEFT JOIN (SELECT a.id_facture, SUM(ta.total_ttc) AS montant
             FROM avoir a
             JOIN document da ON da.id_document = a.id_document AND da.statut = 'EMISE'
             JOIN v_totaux_document ta ON ta.id_document = a.id_document
            GROUP BY a.id_facture) av ON av.id_facture = f.id_document
LEFT JOIN (SELECT id_facture, SUM(montant) AS montant FROM reglement GROUP BY id_facture) rg
       ON rg.id_facture = f.id_document;

-- ---------------------------------------------------------------------------
-- FONCTION 1 — émission d'un document : numéro SANS TROU (RG-14, EBD-05, EF-07)
--   • compteur (type, année, derniere_valeur) incrémenté dans la MÊME transaction, sous SELECT ... FOR UPDATE ;
--   • SECURITY DEFINER : l'appelant n'a aucun droit direct sur la table compteur ;
--   • DEVIS -> ENVOYE ; FACTURE -> EMISE (+ échéance) ; AVOIR -> EMISE (contrôle du plafond, statut de la facture).
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION emettre_document(p_id INTEGER, p_user INTEGER DEFAULT NULL)
RETURNS VARCHAR
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
DECLARE
    v_doc     document%ROWTYPE;
    v_prefixe VARCHAR(3);
    v_statut  VARCHAR(20);
    v_annee   SMALLINT := EXTRACT(YEAR FROM CURRENT_DATE);
    v_n       INTEGER;
    v_numero  VARCHAR(20);
    v_fac     INTEGER;
    v_ttc_f   NUMERIC; v_ttc_a NUMERIC; v_autres NUMERIC; v_regle NUMERIC;
BEGIN
    SELECT * INTO v_doc FROM document WHERE id_document = p_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Document % introuvable.', p_id;
    END IF;
    IF v_doc.statut <> 'BROUILLON' OR v_doc.numero IS NOT NULL THEN
        RAISE EXCEPTION 'Ce document est déjà émis (numéro %).', v_doc.numero;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ligne WHERE id_document = p_id) THEN
        RAISE EXCEPTION 'Impossible d''émettre un document sans ligne.';
    END IF;

    -- plafond d'un avoir : TTC de l'avoir <= TTC facture − autres avoirs émis, et >= règlements déjà reçus
    IF v_doc.type_document = 'AVOIR' THEN
        SELECT id_facture INTO v_fac FROM avoir WHERE id_document = p_id;
        SELECT total_ttc INTO v_ttc_f FROM v_totaux_document WHERE id_document = v_fac;
        SELECT total_ttc INTO v_ttc_a FROM v_totaux_document WHERE id_document = p_id;
        SELECT COALESCE(SUM(t.total_ttc),0) INTO v_autres
          FROM avoir a JOIN document d ON d.id_document = a.id_document AND d.statut = 'EMISE'
          JOIN v_totaux_document t ON t.id_document = a.id_document WHERE a.id_facture = v_fac;
        SELECT COALESCE(SUM(montant),0) INTO v_regle FROM reglement WHERE id_facture = v_fac;
        IF v_ttc_a > v_ttc_f - v_autres THEN
            RAISE EXCEPTION 'Avoir trop élevé : % FCFA, la facture ne peut plus être créditée que de % FCFA.',
                            v_ttc_a, v_ttc_f - v_autres;
        END IF;
        IF v_ttc_f - v_autres - v_ttc_a < v_regle THEN
            RAISE EXCEPTION 'Avoir refusé : la facture a déjà été réglée à hauteur de % FCFA (net après avoir : %).',
                            v_regle, v_ttc_f - v_autres - v_ttc_a;
        END IF;
    END IF;

    CASE v_doc.type_document
        WHEN 'DEVIS'   THEN v_prefixe := 'DEV'; v_statut := 'ENVOYE';
        WHEN 'FACTURE' THEN v_prefixe := 'FAC'; v_statut := 'EMISE';
        WHEN 'AVOIR'   THEN v_prefixe := 'AV';  v_statut := 'EMISE';
    END CASE;

    INSERT INTO compteur (type_document, annee, derniere_valeur)
    VALUES (v_doc.type_document, v_annee, 0)
    ON CONFLICT (type_document, annee) DO NOTHING;

    SELECT derniere_valeur INTO v_n FROM compteur
     WHERE type_document = v_doc.type_document AND annee = v_annee FOR UPDATE;
    v_n := v_n + 1;
    UPDATE compteur SET derniere_valeur = v_n
     WHERE type_document = v_doc.type_document AND annee = v_annee;

    v_numero := v_prefixe || '-' || v_annee || '-' || LPAD(v_n::TEXT, 4, '0');

    UPDATE document
       SET numero = v_numero, date_emission = CURRENT_DATE, statut = v_statut
     WHERE id_document = p_id;

    IF v_doc.type_document = 'FACTURE' THEN
        UPDATE facture SET date_echeance = CURRENT_DATE + delai_paiement_jours WHERE id_document = p_id;
    ELSIF v_doc.type_document = 'AVOIR' THEN
        IF v_ttc_a = v_ttc_f - v_autres THEN                           -- facture entièrement créditée
            UPDATE document SET statut = CASE WHEN v_regle = 0 THEN 'ANNULEE' ELSE 'PAYEE' END WHERE id_document = v_fac;
        ELSIF v_regle > 0 AND v_regle = v_ttc_f - v_autres - v_ttc_a THEN
            UPDATE document SET statut = 'PAYEE' WHERE id_document = v_fac;
        END IF;
    END IF;

    INSERT INTO journal (action, table_cible, id_cible, detail, id_utilisateur)
    VALUES ('EMISSION', 'document', p_id::TEXT, 'Numéro attribué : ' || v_numero,
            COALESCE(p_user, v_doc.id_utilisateur));
    RETURN v_numero;
END;
$$;

-- ---------------------------------------------------------------------------
-- FONCTION 2 — copie des sections/lignes d'un document vers un autre (outil interne)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION copier_contenu_document(p_source INTEGER, p_cible INTEGER)
RETURNS VOID LANGUAGE sql AS $$
    INSERT INTO section (id_document, num_section, titre_section)
        SELECT p_cible, num_section, titre_section FROM section WHERE id_document = p_source;
    INSERT INTO ligne (id_document, num_section, num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes,
                       pu_applique_ht, ref_article)
        SELECT p_cible, num_section, num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes,
               pu_applique_ht, ref_article FROM ligne WHERE id_document = p_source;
$$;

-- FONCTION 3 — EF-13 : dupliquer un devis (nouveau BROUILLON, sans numéro)
CREATE OR REPLACE FUNCTION dupliquer_devis(p_devis INTEGER, p_user INTEGER)
RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE v_new INTEGER;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM devis WHERE id_document = p_devis) THEN
        RAISE EXCEPTION 'Devis % introuvable.', p_devis;
    END IF;
    INSERT INTO document (type_document, taux_remise, montant_remise, exonere, motif_exoneration, code_client,
                          id_adresse_facturation, id_adresse_execution, code_taux, id_utilisateur)
         SELECT 'DEVIS', taux_remise, montant_remise, exonere, motif_exoneration, code_client,
                id_adresse_facturation, id_adresse_execution, code_taux, p_user
           FROM document WHERE id_document = p_devis
     RETURNING id_document INTO v_new;
    INSERT INTO devis (id_document, duree_validite_jours)
         SELECT v_new, duree_validite_jours FROM devis WHERE id_document = p_devis;
    PERFORM copier_contenu_document(p_devis, v_new);
    INSERT INTO journal (action, table_cible, id_cible, detail, id_utilisateur)
    VALUES ('DUPLICATION_DEVIS', 'document', v_new::TEXT, 'Copie du devis ' || p_devis, p_user);
    RETURN v_new;
END;
$$;

-- FONCTION 4 — EF-10 : convertir un devis ACCEPTÉ en facture (brouillon, lignes recopiées, lien id_devis)
CREATE OR REPLACE FUNCTION convertir_devis_en_facture(p_devis INTEGER, p_user INTEGER)
RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE v_new INTEGER; v_st VARCHAR(20);
BEGIN
    SELECT statut INTO v_st FROM document WHERE id_document = p_devis AND type_document = 'DEVIS' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Devis % introuvable.', p_devis; END IF;
    IF v_st <> 'ACCEPTE' THEN
        RAISE EXCEPTION 'Seul un devis ACCEPTÉ peut être converti en facture (statut actuel : %).', v_st;
    END IF;
    IF EXISTS (SELECT 1 FROM facture WHERE id_devis = p_devis) THEN
        RAISE EXCEPTION 'Ce devis a déjà été converti en facture.';
    END IF;
    INSERT INTO document (type_document, taux_remise, montant_remise, exonere, motif_exoneration, code_client,
                          id_adresse_facturation, id_adresse_execution, code_taux, id_utilisateur)
         SELECT 'FACTURE', taux_remise, montant_remise, exonere, motif_exoneration, code_client,
                id_adresse_facturation, id_adresse_execution, code_taux, p_user
           FROM document WHERE id_document = p_devis
     RETURNING id_document INTO v_new;
    INSERT INTO facture (id_document, id_devis) VALUES (v_new, p_devis);
    PERFORM copier_contenu_document(p_devis, v_new);
    INSERT INTO journal (action, table_cible, id_cible, detail, id_utilisateur)
    VALUES ('CONVERSION_DEVIS', 'document', v_new::TEXT, 'Facture issue du devis ' || p_devis, p_user);
    RETURN v_new;
END;
$$;

-- FONCTION 5 — EF-11 : créer un avoir (brouillon) reprenant les lignes de la facture ; l'application
-- peut ensuite retirer des lignes / réduire des quantités (avoir partiel) avant l'émission.
CREATE OR REPLACE FUNCTION creer_avoir(p_facture INTEGER, p_user INTEGER, p_motif VARCHAR)
RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE v_new INTEGER; v_st VARCHAR(20);
BEGIN
    SELECT statut INTO v_st FROM document WHERE id_document = p_facture AND type_document = 'FACTURE';
    IF NOT FOUND THEN RAISE EXCEPTION 'Facture % introuvable.', p_facture; END IF;
    IF v_st = 'BROUILLON' THEN RAISE EXCEPTION 'Un avoir ne peut corriger qu''une facture émise.'; END IF;
    INSERT INTO document (type_document, taux_remise, montant_remise, exonere, motif_exoneration, code_client,
                          id_adresse_facturation, id_adresse_execution, code_taux, id_utilisateur)
         SELECT 'AVOIR', taux_remise, montant_remise, exonere, motif_exoneration, code_client,
                id_adresse_facturation, id_adresse_execution, code_taux, p_user
           FROM document WHERE id_document = p_facture
     RETURNING id_document INTO v_new;
    INSERT INTO avoir (id_document, motif_avoir, id_facture) VALUES (v_new, p_motif, p_facture);
    PERFORM copier_contenu_document(p_facture, v_new);
    INSERT INTO journal (action, table_cible, id_cible, detail, id_utilisateur)
    VALUES ('CREATION_AVOIR', 'document', v_new::TEXT, 'Avoir sur la facture ' || p_facture, p_user);
    RETURN v_new;
END;
$$;

-- FONCTION 6 — EF-09 : expiration automatique des devis envoyés dont la validité est dépassée
CREATE OR REPLACE FUNCTION expirer_devis()
RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE v_n INTEGER;
BEGIN
    UPDATE document d SET statut = 'EXPIRE'
      FROM devis dv
     WHERE dv.id_document = d.id_document AND d.type_document = 'DEVIS' AND d.statut = 'ENVOYE'
       AND d.date_emission + dv.duree_validite_jours < CURRENT_DATE;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    RETURN v_n;
END;
$$;

DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_factures') THEN
    GRANT SELECT ON v_montant_ligne, v_sous_total_section, v_totaux_document, v_reste_a_payer
       TO app_factures, af_comptable, af_lecture;
  END IF;
END $$;
