-- 01_schema.sql — Projet « Factures & Devis » — AureviaFact (Aurevia Solutions SARL, fictive)
-- PostgreSQL >= 16 — 17 relations, 3FN, MCD de référence (héritage XT : DOCUMENT -> DEVIS / FACTURE / AVOIR)
-- Rejouable : supprime d'abord les objets existants (EBD-11). ATTENTION : efface les données.

-- Nettoyage : permet de rejouer le script (EBD-11)
DROP VIEW IF EXISTS v_reste_a_payer, v_totaux_document, v_sous_total_section, v_montant_ligne;
DROP TABLE IF EXISTS
    ligne, section, reglement, avoir, facture, devis, document,
    journal, article, adresse, compteur,
    utilisateur, taux_tva, unite, famille, client, entreprise
CASCADE;

-- ---------- 1. TABLES DE RÉFÉRENCE ----------
CREATE TABLE entreprise (
    id_entreprise       SMALLINT      PRIMARY KEY DEFAULT 1,
    raison_sociale      VARCHAR(100)  NOT NULL,
    sigle               VARCHAR(20)   NOT NULL,
    forme_juridique     VARCHAR(20)   NOT NULL,
    capital             NUMERIC(14,0) NOT NULL,
    slogan              VARCHAR(120),
    activite            VARCHAR(120),
    quartier            VARCHAR(80)   NOT NULL,
    ville               VARCHAR(80)   NOT NULL,
    boite_postale       VARCHAR(30),
    telephone           VARCHAR(20)   NOT NULL,
    email               VARCHAR(120)  NOT NULL,
    site_web            VARCHAR(120),
    niu                 VARCHAR(40)   NOT NULL,
    rccm                VARCHAR(40)   NOT NULL,
    banque              VARCHAR(80)   NOT NULL,
    rib                 VARCHAR(40)   NOT NULL,
    compte_mobile_money VARCHAR(30),
    conditions_generales TEXT         NOT NULL,
    logo                BYTEA,
    cachet              BYTEA,
    signature           BYTEA,
    nom_signataire      VARCHAR(100),
    qualite_signataire  VARCHAR(60),
    CONSTRAINT ck_entreprise_unique  CHECK (id_entreprise = 1),
    CONSTRAINT ck_entreprise_capital CHECK (capital >= 0),
    CONSTRAINT ck_entreprise_mail    CHECK (email LIKE '%.example')
);

CREATE TABLE client (
    code_client      VARCHAR(20)   PRIMARY KEY,
    type_client      VARCHAR(2)    NOT NULL,
    nom_client       VARCHAR(150)  NOT NULL,
    niu_client       VARCHAR(40),
    telephone        VARCHAR(20),
    email            VARCHAR(120),
    archive          BOOLEAN       NOT NULL DEFAULT FALSE,
    CONSTRAINT ck_client_type CHECK (type_client IN ('PP','PM')),
    CONSTRAINT ck_client_niu  CHECK (type_client = 'PP' OR niu_client IS NOT NULL),
    CONSTRAINT uq_client_niu  UNIQUE (niu_client)
);

CREATE TABLE famille (
    code_famille     VARCHAR(10)   PRIMARY KEY,
    libelle_famille  VARCHAR(80)   NOT NULL,
    CONSTRAINT uq_famille_libelle UNIQUE (libelle_famille)
);

CREATE TABLE unite (
    code_unite       VARCHAR(10)   PRIMARY KEY,
    libelle_unite    VARCHAR(50)   NOT NULL,
    CONSTRAINT uq_unite_libelle UNIQUE (libelle_unite),
    CONSTRAINT ck_unite_liste CHECK (code_unite IN ('U','ml','m2','RQ','FF','kg','h','j'))
);

CREATE TABLE taux_tva (
    code_taux        VARCHAR(10)   PRIMARY KEY,
    libelle_taux     VARCHAR(60)   NOT NULL,
    taux             NUMERIC(5,2)  NOT NULL,
    date_effet       DATE          NOT NULL,
    CONSTRAINT ck_taux_borne CHECK (taux >= 0 AND taux <= 100)
);

CREATE TABLE utilisateur (
    id_utilisateur    INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    login             VARCHAR(40)  NOT NULL,
    nom_utilisateur   VARCHAR(100) NOT NULL,
    hash_mot_de_passe VARCHAR(255) NOT NULL,
    role              VARCHAR(15)  NOT NULL,
    actif             BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_utilisateur_login UNIQUE (login),
    CONSTRAINT ck_utilisateur_role CHECK (role IN ('ADMIN','COMMERCIAL','COMPTABLE','LECTEUR'))
);

-- ---------- 2. ADRESSE, ARTICLE, JOURNAL ----------
CREATE TABLE adresse (
    id_adresse       INTEGER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code_client      VARCHAR(20)   NOT NULL,
    nature_adresse   VARCHAR(15)   NOT NULL,
    rue              VARCHAR(150),
    quartier         VARCHAR(80),
    ville            VARCHAR(80)   NOT NULL,
    boite_postale    VARCHAR(30),
    CONSTRAINT fk_adresse_client FOREIGN KEY (code_client) REFERENCES client(code_client)
               ON DELETE RESTRICT,
    CONSTRAINT ck_adresse_type CHECK (nature_adresse IN ('FACTURATION','CHANTIER','LIVRAISON')),
    CONSTRAINT uq_adresse_client UNIQUE (id_adresse, code_client)
);
CREATE INDEX ix_adresse_client ON adresse(code_client);

CREATE TABLE article (
    ref_article       VARCHAR(20)   PRIMARY KEY,
    designation       VARCHAR(200)  NOT NULL,
    nature_article    VARCHAR(10)   NOT NULL,
    prix_catalogue_ht NUMERIC(14,0) NOT NULL,
    code_unite        VARCHAR(10)   NOT NULL,
    code_famille      VARCHAR(10)   NOT NULL,
    archive           BOOLEAN       NOT NULL DEFAULT FALSE,
    CONSTRAINT uq_article_designation UNIQUE (designation),
    CONSTRAINT fk_article_unite   FOREIGN KEY (code_unite)   REFERENCES unite(code_unite)
               ON DELETE RESTRICT,
    CONSTRAINT fk_article_famille FOREIGN KEY (code_famille) REFERENCES famille(code_famille)
               ON DELETE RESTRICT,
    CONSTRAINT ck_article_nature  CHECK (nature_article IN ('PRODUIT','SERVICE','MO')),
    CONSTRAINT ck_article_prix    CHECK (prix_catalogue_ht > 0)
);
CREATE INDEX ix_article_famille ON article(code_famille);

CREATE TABLE journal (
    id_journal       BIGINT        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    horodatage       TIMESTAMPTZ   NOT NULL DEFAULT now(),
    action           VARCHAR(30)   NOT NULL,
    table_cible      VARCHAR(40)   NOT NULL,
    id_cible         VARCHAR(40),
    detail           TEXT,
    id_utilisateur   INTEGER       NOT NULL,
    CONSTRAINT fk_journal_utilisateur FOREIGN KEY (id_utilisateur)
               REFERENCES utilisateur(id_utilisateur) ON DELETE RESTRICT
);
CREATE INDEX ix_journal_user_date ON journal(id_utilisateur, horodatage);

-- ---------- 3. DOCUMENT et héritage XT ----------
CREATE TABLE document (
    id_document            INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_document          VARCHAR(7)   NOT NULL,
    numero                 VARCHAR(20),
    date_creation          DATE         NOT NULL DEFAULT CURRENT_DATE,
    date_emission          DATE,
    statut                 VARCHAR(20)  NOT NULL DEFAULT 'BROUILLON',
    taux_remise            NUMERIC(5,2),
    montant_remise         NUMERIC(14,0),
    exonere                BOOLEAN      NOT NULL DEFAULT FALSE,
    motif_exoneration      VARCHAR(200),
    code_client            VARCHAR(20)  NOT NULL,
    id_adresse_facturation INTEGER      NOT NULL,
    id_adresse_execution   INTEGER,
    code_taux              VARCHAR(10)  NOT NULL,
    id_utilisateur         INTEGER      NOT NULL,

    CONSTRAINT fk_doc_client   FOREIGN KEY (code_client) REFERENCES client(code_client)
               ON DELETE RESTRICT,
    CONSTRAINT fk_doc_taux     FOREIGN KEY (code_taux) REFERENCES taux_tva(code_taux)
               ON DELETE RESTRICT,
    CONSTRAINT fk_doc_user     FOREIGN KEY (id_utilisateur) REFERENCES utilisateur(id_utilisateur)
               ON DELETE RESTRICT,
    CONSTRAINT fk_doc_adr_fact FOREIGN KEY (id_adresse_facturation, code_client)
               REFERENCES adresse(id_adresse, code_client) ON DELETE RESTRICT,
    CONSTRAINT fk_doc_adr_exec FOREIGN KEY (id_adresse_execution, code_client)
               REFERENCES adresse(id_adresse, code_client) ON DELETE RESTRICT,

    CONSTRAINT ck_doc_type   CHECK (type_document IN ('DEVIS','FACTURE','AVOIR')),
    CONSTRAINT ck_doc_statut CHECK (
         (type_document = 'DEVIS'   AND statut IN ('BROUILLON','ENVOYE','ACCEPTE','REFUSE','EXPIRE'))
      OR (type_document = 'FACTURE' AND statut IN ('BROUILLON','EMISE','PARTIELLE','PAYEE','ANNULEE'))
      OR (type_document = 'AVOIR'   AND statut IN ('BROUILLON','EMISE'))),
    CONSTRAINT ck_document_remise_exclusive CHECK (taux_remise IS NULL OR montant_remise IS NULL),
    CONSTRAINT ck_doc_taux_remise    CHECK (taux_remise IS NULL OR taux_remise BETWEEN 0 AND 100),
    CONSTRAINT ck_doc_montant_remise CHECK (montant_remise IS NULL OR montant_remise >= 0),
    CONSTRAINT ck_doc_exo    CHECK ((exonere AND motif_exoneration IS NOT NULL)
                                 OR (NOT exonere AND motif_exoneration IS NULL)),
    CONSTRAINT ck_doc_emis   CHECK (statut = 'BROUILLON'
                                    OR (numero IS NOT NULL AND date_emission IS NOT NULL)),
    CONSTRAINT ck_doc_numero CHECK (numero IS NULL OR
         (type_document = 'DEVIS'   AND numero ~ '^DEV-[0-9]{4}-[0-9]{4}$')
      OR (type_document = 'FACTURE' AND numero ~ '^FAC-[0-9]{4}-[0-9]{4}$')
      OR (type_document = 'AVOIR'   AND numero ~ '^AV-[0-9]{4}-[0-9]{4}$')),
    CONSTRAINT ck_doc_dates  CHECK (date_emission IS NULL OR date_emission >= date_creation),
    CONSTRAINT uq_doc_numero UNIQUE (type_document, numero),
    CONSTRAINT uq_doc_type   UNIQUE (id_document, type_document)
);
CREATE INDEX ix_doc_client ON document(code_client);
CREATE INDEX ix_doc_user   ON document(id_utilisateur);

CREATE TABLE devis (
    id_document          INTEGER     PRIMARY KEY,
    type_document        VARCHAR(7)  NOT NULL DEFAULT 'DEVIS',
    duree_validite_jours SMALLINT    NOT NULL DEFAULT 30,
    CONSTRAINT ck_devis_type  CHECK (type_document = 'DEVIS'),
    CONSTRAINT ck_devis_duree CHECK (duree_validite_jours > 0),
    CONSTRAINT fk_devis_doc   FOREIGN KEY (id_document, type_document)
               REFERENCES document(id_document, type_document) ON DELETE CASCADE
);

CREATE TABLE facture (
    id_document      INTEGER     PRIMARY KEY,
    type_document    VARCHAR(7)  NOT NULL DEFAULT 'FACTURE',
    date_echeance    DATE,
    delai_paiement_jours SMALLINT NOT NULL DEFAULT 30,
    id_devis         INTEGER,
    CONSTRAINT ck_facture_type  CHECK (type_document = 'FACTURE'),
    CONSTRAINT fk_facture_doc   FOREIGN KEY (id_document, type_document)
               REFERENCES document(id_document, type_document) ON DELETE CASCADE,
    CONSTRAINT ck_facture_delai CHECK (delai_paiement_jours BETWEEN 0 AND 365),
    CONSTRAINT fk_facture_devis FOREIGN KEY (id_devis) REFERENCES devis(id_document)
               ON DELETE RESTRICT,
    CONSTRAINT uq_facture_devis UNIQUE (id_devis)      -- un devis ne produit qu'UNE facture (EF-10)
);

CREATE TABLE avoir (
    id_document         INTEGER      PRIMARY KEY,
    type_document       VARCHAR(7)   NOT NULL DEFAULT 'AVOIR',
    motif_avoir         VARCHAR(200) NOT NULL,
    id_facture         INTEGER      NOT NULL,
    CONSTRAINT ck_avoir_type    CHECK (type_document = 'AVOIR'),
    CONSTRAINT fk_avoir_doc     FOREIGN KEY (id_document, type_document)
               REFERENCES document(id_document, type_document) ON DELETE CASCADE,
    CONSTRAINT fk_avoir_facture FOREIGN KEY (id_facture) REFERENCES facture(id_document)
               ON DELETE RESTRICT
);
CREATE INDEX ix_avoir_facture ON avoir(id_facture);

CREATE TABLE reglement (
    id_facture         INTEGER       NOT NULL,
    num_reglement      SMALLINT      NOT NULL,
    date_reglement     DATE          NOT NULL,
    montant            NUMERIC(14,0) NOT NULL,
    mode_paiement      VARCHAR(15)   NOT NULL,
    ref_paiement       VARCHAR(60),
    PRIMARY KEY (id_facture, num_reglement),
    CONSTRAINT fk_reglement_facture FOREIGN KEY (id_facture) REFERENCES facture(id_document)
               ON DELETE RESTRICT,
    CONSTRAINT ck_reglement_montant CHECK (montant > 0),
    CONSTRAINT ck_reglement_mode    CHECK (mode_paiement IN ('ESPECES','VIREMENT','CHEQUE','MOBILE_MONEY'))
);

-- ---------- 4. SECTIONS et LIGNES ----------
CREATE TABLE section (
    id_document    INTEGER      NOT NULL,
    num_section    SMALLINT     NOT NULL,
    titre_section  VARCHAR(150) NOT NULL,
    PRIMARY KEY (id_document, num_section),
    CONSTRAINT fk_section_doc FOREIGN KEY (id_document) REFERENCES document(id_document)
               ON DELETE CASCADE,
    CONSTRAINT ck_section_num CHECK (num_section > 0)
);

CREATE TABLE ligne (
    id_document     INTEGER       NOT NULL,
    num_section     SMALLINT      NOT NULL,
    num_ligne       SMALLINT      NOT NULL,
    libelle_ligne   VARCHAR(200)  NOT NULL,
    quantite        NUMERIC(12,2),
    nb_jours        NUMERIC(12,2),
    nb_personnes    SMALLINT,
    pu_applique_ht  NUMERIC(14,0) NOT NULL,
    ref_article     VARCHAR(20)   NOT NULL,
    PRIMARY KEY (id_document, num_section, num_ligne),
    CONSTRAINT fk_ligne_section FOREIGN KEY (id_document, num_section)
               REFERENCES section(id_document, num_section) ON DELETE CASCADE,
    CONSTRAINT fk_ligne_article FOREIGN KEY (ref_article) REFERENCES article(ref_article)
               ON DELETE RESTRICT,
    CONSTRAINT ck_ligne_pu      CHECK (pu_applique_ht > 0),
    CONSTRAINT ck_ligne_num     CHECK (num_ligne > 0),
    CONSTRAINT ck_ligne_quantite_ou_mo CHECK (
         (quantite IS NOT NULL AND quantite > 0 AND nb_jours IS NULL AND nb_personnes IS NULL)
      OR (quantite IS NULL AND nb_jours > 0 AND nb_personnes > 0))
);
CREATE INDEX ix_ligne_article ON ligne(ref_article);

-- ---------- 5. TABLE TECHNIQUE ----------
CREATE TABLE compteur (
    type_document  VARCHAR(7) NOT NULL,
    annee          SMALLINT   NOT NULL,
    derniere_valeur INTEGER    NOT NULL DEFAULT 0,
    PRIMARY KEY (type_document, annee),
    CONSTRAINT ck_compteur_type   CHECK (type_document IN ('DEVIS','FACTURE','AVOIR')),
    CONSTRAINT ck_compteur_numero CHECK (derniere_valeur >= 0)
);
