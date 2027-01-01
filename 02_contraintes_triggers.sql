-- 02_contraintes_triggers.sql — contraintes complémentaires, index justifiés, déclencheurs (EBD-03, 06, 09)
-- Rejouable (DROP ... IF EXISTS / CREATE OR REPLACE). Ne supprime aucune donnée.
-- À exécuter APRÈS 01_schema.sql. Les contraintes de base (CHECK, UNIQUE, FK) sont dans 01_schema.sql ;
-- on trouve ici ce qui demande du code : déclencheurs RG-15, RG-18, cohérence des avoirs, et les index.

-- ---------------------------------------------------------------------------
-- 1. INDEX (EBD-09) — chacun est justifié par une requête ; plans d'exécution dans 05_requetes_metier.sql
-- ---------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS ix_client_nom_lower   ON client (lower(nom_client) text_pattern_ops);      -- EF-02 recherche par nom
CREATE INDEX IF NOT EXISTS ix_doc_type_statut    ON document (type_document, statut, date_emission);   -- listes par statut, devis à relancer
CREATE INDEX IF NOT EXISTS ix_doc_devis_a_expirer ON document (date_emission) WHERE type_document = 'DEVIS' AND statut = 'ENVOYE'; -- EF-09 expiration
CREATE INDEX IF NOT EXISTS ix_reglement_date     ON reglement (date_reglement);                         -- encaissements par mois

-- ---------------------------------------------------------------------------
-- 2. RG-15 / EBD-06 : une facture émise est IMMUABLE (document, sections, lignes)
--    UPDATE autorisé sur document uniquement si SEULE la colonne « statut » change (payée, annulée...).
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_document_facture_immuable()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.type_document = 'FACTURE' AND OLD.statut <> 'BROUILLON' THEN
        IF TG_OP = 'DELETE' THEN
            RAISE EXCEPTION 'Facture % émise : suppression interdite (RG-15). Émettre un avoir.', OLD.numero;
        END IF;
        IF (to_jsonb(OLD) - 'statut') IS DISTINCT FROM (to_jsonb(NEW) - 'statut') THEN
            RAISE EXCEPTION 'Facture % émise : modification interdite (RG-15). Émettre un avoir.', OLD.numero;
        END IF;
    END IF;
    IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_document_immuable ON document;
CREATE TRIGGER trg_document_immuable
    BEFORE UPDATE OR DELETE ON document
    FOR EACH ROW EXECUTE FUNCTION trg_document_facture_immuable();

CREATE OR REPLACE FUNCTION trg_lignes_facture_immuables()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
    v_id     INTEGER := CASE WHEN TG_OP = 'DELETE' THEN OLD.id_document ELSE NEW.id_document END;
    v_type   VARCHAR(7);
    v_statut VARCHAR(20);
BEGIN
    SELECT type_document, statut INTO v_type, v_statut FROM document WHERE id_document = v_id;
    IF FOUND AND v_type = 'FACTURE' AND v_statut <> 'BROUILLON' THEN
        RAISE EXCEPTION 'Facture émise : ses sections et lignes sont immuables (RG-15).';
    END IF;
    IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_ligne_immuable ON ligne;
CREATE TRIGGER trg_ligne_immuable
    BEFORE INSERT OR UPDATE OR DELETE ON ligne
    FOR EACH ROW EXECUTE FUNCTION trg_lignes_facture_immuables();

DROP TRIGGER IF EXISTS trg_section_immuable ON section;
CREATE TRIGGER trg_section_immuable
    BEFORE INSERT OR UPDATE OR DELETE ON section
    FOR EACH ROW EXECUTE FUNCTION trg_lignes_facture_immuables();

-- ---------------------------------------------------------------------------
-- 3. RG-18 / EF-12 : somme des règlements <= TTC de la facture (net des avoirs émis),
--    + mise à jour du statut de la facture (EMISE -> PARTIELLE -> PAYEE).
--    Verrou sur la ligne document : deux règlements simultanés ne peuvent pas dépasser le TTC.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_reglement_controle()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
    v_statut  VARCHAR(20);
    v_ttc     NUMERIC;
    v_avoirs  NUMERIC;
    v_deja    NUMERIC;
    v_total   NUMERIC;
BEGIN
    SELECT statut INTO v_statut FROM document
     WHERE id_document = NEW.id_facture AND type_document = 'FACTURE' FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Facture % introuvable.', NEW.id_facture;
    END IF;
    IF v_statut NOT IN ('EMISE','PARTIELLE') THEN
        RAISE EXCEPTION 'Règlement refusé : la facture est au statut % (seules EMISE et PARTIELLE acceptent un règlement).', v_statut;
    END IF;
    SELECT total_ttc INTO v_ttc FROM v_totaux_document WHERE id_document = NEW.id_facture;
    SELECT COALESCE(SUM(t.total_ttc),0) INTO v_avoirs
      FROM avoir a JOIN document d ON d.id_document = a.id_document AND d.statut = 'EMISE'
      JOIN v_totaux_document t ON t.id_document = a.id_document
     WHERE a.id_facture = NEW.id_facture;
    SELECT COALESCE(SUM(montant),0) INTO v_deja FROM reglement
     WHERE id_facture = NEW.id_facture
       AND (TG_OP = 'INSERT' OR num_reglement <> OLD.num_reglement);
    v_total := v_deja + NEW.montant;
    IF v_total > v_ttc - v_avoirs THEN
        RAISE EXCEPTION 'Règlement refusé (RG-18) : total réglé % > net à payer % (TTC % − avoirs %).',
                        v_total, v_ttc - v_avoirs, v_ttc, v_avoirs;
    END IF;
    UPDATE document SET statut = CASE WHEN v_total = v_ttc - v_avoirs THEN 'PAYEE' ELSE 'PARTIELLE' END
     WHERE id_document = NEW.id_facture;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_reglement ON reglement;
CREATE TRIGGER trg_reglement
    BEFORE INSERT OR UPDATE ON reglement
    FOR EACH ROW EXECUTE FUNCTION trg_reglement_controle();

-- ---------------------------------------------------------------------------
-- 4. Cohérence d'un avoir (EF-11) : il corrige une facture ÉMISE du MÊME client.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_avoir_coherence()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE v_cli_a VARCHAR(20); v_cli_f VARCHAR(20); v_st VARCHAR(20);
BEGIN
    SELECT code_client INTO v_cli_a FROM document WHERE id_document = NEW.id_document;
    SELECT code_client, statut INTO v_cli_f, v_st FROM document WHERE id_document = NEW.id_facture;
    IF v_st = 'BROUILLON' THEN
        RAISE EXCEPTION 'Un avoir ne peut corriger qu''une facture émise.';
    END IF;
    IF v_cli_a <> v_cli_f THEN
        RAISE EXCEPTION 'L''avoir doit être établi pour le même client que la facture.';
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_avoir_coherence ON avoir;
CREATE TRIGGER trg_avoir_coherence
    BEFORE INSERT ON avoir
    FOR EACH ROW EXECUTE FUNCTION trg_avoir_coherence();
