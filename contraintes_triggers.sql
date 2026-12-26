
-- Nettoyage
DROP TRIGGER IF EXISTS trg_generer_numero_document ON document;
DROP TRIGGER IF EXISTS trg_interdire_modif_facture ON facture;
DROP TRIGGER IF EXISTS trg_interdire_modif_ligne ON ligne;




-- 1. Fonction du trigger de numérotation
CREATE OR REPLACE FUNCTION fn_generer_numero_document()
RETURNS TRIGGER AS $$
DECLARE
    v_annee INT;
    v_dernier_numero INT;
    v_prefixe VARCHAR(10);
BEGIN
    -- On ne génère le numéro que si le document est émis/validé (et que le numéro est vide)
    IF NEW.statut IN ('EMIS', 'PAYE', 'PARTIELLEMENT_PAYE') AND NEW.numero IS NULL THEN
        
        v_annee := EXTRACT(YEAR FROM CURRENT_DATE);
        
        -- Définir le préfixe selon le type
        v_prefixe := CASE NEW.type_document 
            WHEN 'DEVIS' THEN 'DEV'
            WHEN 'FACTURE' THEN 'FAC'
            WHEN 'AVOIR' THEN 'AVR'
            ELSE 'DOC'
        END;

        -- Insertion du compteur s'il n'existe pas pour cette année/type
        INSERT INTO compteur (type_document, annee, dernier_numero)
        VALUES (NEW.type_document, v_annee, 0)
        ON CONFLICT (type_document, annee) DO NOTHING;

        -- VERROUILLAGE (SELECT ... FOR UPDATE) pour éviter les doublons (concurrence)
        SELECT dernier_numero INTO v_dernier_numero
        FROM compteur
        WHERE type_document = NEW.type_document AND annee = v_annee
        FOR UPDATE;

        -- Incrémentation
        v_dernier_numero := v_dernier_numero + 1;

        -- Mise à jour du compteur
        UPDATE compteur 
        SET dernier_numero = v_dernier_numero
        WHERE type_document = NEW.type_document AND annee = v_annee;

        -- Attribution du numéro au document (ex: FAC-2024-0001)
        NEW.numero := v_prefixe  ||'-' || v_annee || '-' || LPAD(v_dernier_numero::TEXT, 4, '0');
        NEW.date_emission := CURRENT_DATE; -- On met la date d'émission à ce moment-là
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Création du trigger
CREATE TRIGGER trg_generer_numero_document
BEFORE INSERT OR UPDATE ON document
FOR EACH ROW
EXECUTE FUNCTION fn_generer_numero_document();


-- 1. Fonction pour la table facture (empêche la modification/suppression)
CREATE OR REPLACE FUNCTION fn_interdire_modif_facture_emise()
RETURNS TRIGGER AS $$
BEGIN
    -- On vérifie le statut du document parent (via l'id_document)
    IF EXISTS (
        SELECT 1 FROM document 
        WHERE id_document = OLD.id_document 
        AND statut <> 'BROUILLON'
    ) THEN
        RAISE EXCEPTION 'Action interdite : Impossible de modifier ou supprimer une facture émise (id: %).', OLD.id_document;
    END IF;
    
    -- Si c'est un DELETE, on autorise (on renvoie OLD). Si UPDATE, on renvoie NEW.
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Trigger sur la table facture
CREATE TRIGGER trg_interdire_modif_facture
BEFORE UPDATE OR DELETE ON facture
FOR EACH ROW EXECUTE FUNCTION fn_interdire_modif_facture_emise();


-- 2. Fonction pour la table ligne (empêche de modifier les lignes d'une facture émise)
CREATE OR REPLACE FUNCTION fn_interdire_modif_ligne_facture_emise()
RETURNS TRIGGER AS $$
DECLARE
    v_id_doc INT;
BEGIN
    -- Récupérer l'id_document à partir de la section (que ce soit pour OLD ou NEW)
    IF TG_OP = 'DELETE' THEN
        SELECT id_document INTO v_id_doc FROM section WHERE num_section = OLD.num_section;
    ELSE
        SELECT id_document INTO v_id_doc FROM section WHERE num_section = NEW.num_section;
    END IF;

    -- Vérifier si le document est émis
    IF EXISTS (
        SELECT 1 FROM document 
        WHERE id_document = v_id_doc 
        AND type_document = 'FACTURE'
        AND statut <> 'BROUILLON'
    ) THEN
        RAISE EXCEPTION 'Action interdite : Impossible de modifier/supprimer les lignes d''une facture émise (doc id: %).', v_id_doc;
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Trigger sur la table ligne
CREATE TRIGGER trg_interdire_modif_ligne
BEFORE UPDATE OR DELETE ON ligne
FOR EACH ROW EXECUTE FUNCTION fn_interdire_modif_ligne_facture_emise();


SELECT proname AS nom_fonction,
	prosrc AS code_source
FROM pg_proc
WHERE proname LIKE 'fn_%';