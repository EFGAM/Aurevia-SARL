-- 06_roles.sql — EBD-10 : trois rôles SQL distincts ; l'application ne se connecte JAMAIS en postgres.
-- À exécuter en super-utilisateur après 01 → 05. Rejouable. CHANGER le mot de passe avant tout usage réel.
--   app_factures : LOGIN, utilisé par l'application (jamais de DDL, jamais de DELETE sur les documents,
--                  aucun droit direct sur la table compteur : seule la fonction SECURITY DEFINER emettre_document la modifie)
--   af_comptable : NOLOGIN, factures/règlements (SET ROLE pour démontrer le REVOKE)
--   af_lecture   : NOLOGIN, lecture seule

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_factures') THEN
    CREATE ROLE app_factures LOGIN PASSWORD 'ChangeMe_fictif_2026';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'af_comptable') THEN CREATE ROLE af_comptable NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'af_lecture')   THEN CREATE ROLE af_lecture   NOLOGIN; END IF;
END $$;

REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM app_factures, af_comptable, af_lecture;

GRANT USAGE ON SCHEMA public TO app_factures, af_comptable, af_lecture;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_factures, af_comptable, af_lecture;
REVOKE SELECT ON utilisateur FROM af_lecture;               -- pas de lecture des hachés pour le rôle « lecture »
GRANT SELECT (id_utilisateur, login, nom_utilisateur, role, actif) ON utilisateur TO af_lecture;

-- application
GRANT INSERT, UPDATE ON document, devis, facture, avoir, section, ligne, journal, reglement TO app_factures;
GRANT INSERT, UPDATE ON client, adresse, article, entreprise, taux_tva TO app_factures;
GRANT UPDATE (hash_mot_de_passe, actif, nom_utilisateur, role) ON utilisateur TO app_factures;
GRANT INSERT ON utilisateur TO app_factures;
GRANT DELETE ON section, ligne TO app_factures;              -- édition d'un brouillon uniquement (trigger si facture émise)
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO app_factures;
GRANT EXECUTE ON FUNCTION emettre_document(INTEGER, INTEGER), copier_contenu_document(INTEGER, INTEGER),
      dupliquer_devis(INTEGER, INTEGER), convertir_devis_en_facture(INTEGER, INTEGER),
      creer_avoir(INTEGER, INTEGER, VARCHAR), expirer_devis() TO app_factures;

-- comptable : règlements et lecture ; peut émettre
GRANT INSERT, UPDATE ON reglement TO af_comptable;
GRANT UPDATE (statut) ON document TO af_comptable;
GRANT INSERT ON journal TO af_comptable;
GRANT EXECUTE ON FUNCTION emettre_document(INTEGER, INTEGER) TO af_comptable;
