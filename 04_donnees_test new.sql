-- ============================================================================
-- Fichier : 04_donnees_test.sql
-- Projet  : Factures & Devis (ENSPY - Cours de Bases de Données 2026-2027)
-- Objet   : Jeu de données fictif (Exigence EBD-12 & Cas de test CT-01)
-- SGBD    : PostgreSQL 16/18 (Aligné sur Schema SQL.sql corrigé)
-- ============================================================================

BEGIN;

TRUNCATE TABLE
    entreprise, client, adresse, article, document, devis, facture, avoir,
    reglement, section, ligne, utilisateur, journal, unite, famille, taux_tva,
    compteur
RESTART IDENTITY CASCADE;

-- 1. Entreprise fictive émettrice (1 ligne)
INSERT INTO entreprise (
    id_entreprise, raison_sociale, sigle, niu, rccm,
    coordonnees, banque_et_rib, conditions, logo, cachet, signature
) VALUES (
    1,
    'AUREVIA SOLUTIONS TECHNOLOGIQUES SARL (Capital : 2 000 000 FCFA)',
    'AUREVIA-TECH',
    'M012600009999X (fictif)',
    'RC/YAO/2026/B/0099 (fictif)',
    'Quartier Bastos, BP 10099 Yaoundé, Cameroun | Tél: +237 600 00 00 01 / +237 600 00 00 02 | Email: contact@aurevia-tech.example | Web: https://www.aurevia-tech.example | Slogan: L''ingénierie électrique et industrielle de précision',
    'Banque Fictive du Cameroun (BFC) - RIB: 10001 06800 00001234567 89 | Mobile Money: +237 600 00 00 03',
    'Devis valables 30 jours. Paiement à 30 jours nets par virement, chèque ou Mobile Money. Pénalités de retard : 1,5% par mois.',
    'assets/logo_aurevia.png',
    'assets/cachet_aurevia.png',
    'assets/signature_gerant.png'
);

-- 2. Utilisateurs (3 rôles : ADMINISTRATEUR, COMMERCIAL, COMPTABLE)
INSERT INTO utilisateur (id_utilisateur, login, nom_utilisateur, hash_mot_de_passe, role, actif) VALUES (1, 'admin.demo', 'MBARGA Jean-Paul (Fictif)', '$2b$12$KIX9v8ExampleHashAdmin00000000000000000000000001', 'ADMINISTRATEUR', TRUE);
INSERT INTO utilisateur (id_utilisateur, login, nom_utilisateur, hash_mot_de_passe, role, actif) VALUES (2, 'comm.demo', 'NDONGO Claire (Fictif)', '$2b$12$KIX9v8ExampleHashCommer0000000000000000000000002', 'COMMERCIAL', TRUE);
INSERT INTO utilisateur (id_utilisateur, login, nom_utilisateur, hash_mot_de_passe, role, actif) VALUES (3, 'compta.demo', 'FOTSO Alain (Fictif)', '$2b$12$KIX9v8ExampleHashCompta0000000000000000000000003', 'COMPTABLE', TRUE);

-- 3. Unités, Familles et Taux TVA
INSERT INTO unite (code_unite, libelle_unite) VALUES ('U', 'Unité');
INSERT INTO unite (code_unite, libelle_unite) VALUES ('ml', 'Mètre linéaire');
INSERT INTO unite (code_unite, libelle_unite) VALUES ('m2', 'Mètre carré');
INSERT INTO unite (code_unite, libelle_unite) VALUES ('RQ', 'Rouleau');
INSERT INTO unite (code_unite, libelle_unite) VALUES ('FF', 'Forfait');
INSERT INTO unite (code_unite, libelle_unite) VALUES ('kg', 'Kilogramme');
INSERT INTO unite (code_unite, libelle_unite) VALUES ('h', 'Heure');
INSERT INTO unite (code_unite, libelle_unite) VALUES ('j', 'Jour');

INSERT INTO famille (code_famille, libelle_famille) VALUES ('FAM-CAB', 'Câblage et conducteurs');
INSERT INTO famille (code_famille, libelle_famille) VALUES ('FAM-APP', 'Appareillage électrique');
INSERT INTO famille (code_famille, libelle_famille) VALUES ('FAM-PRO', 'Protection et tableaux');
INSERT INTO famille (code_famille, libelle_famille) VALUES ('FAM-ECL', 'Éclairage industriel et tertiaire');
INSERT INTO famille (code_famille, libelle_famille) VALUES ('FAM-TER', 'Mise à la terre et parafoudre');
INSERT INTO famille (code_famille, libelle_famille) VALUES ('FAM-MOE', 'Main-dœuvre et prestations');

INSERT INTO taux_tva (code_taux, libelle_taux, taux, date_effet) VALUES ('TVA-STD', 'TVA Cameroun Standard', 19.25, '2026-01-01');
INSERT INTO taux_tva (code_taux, libelle_taux, taux, date_effet) VALUES ('TVA-EXO', 'Exonération légale', 0.00, '2026-01-01');

-- 4. Clients fictifs (25) et leurs adresses (50)
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-001', 'MORALE', 'SOCIETE IMMOBILIERE DU CENTRE SARL (Fictif)', 'M012600001001A', '+237 600 10 01 01', 'client01@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (1, 'Facturation', 'Rue Fictive 101', 'Nlongkak', 'Douala', 'BP 2001', 'CLI-001');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (2, 'Livraison', 'Site Chantier 201', 'Akwa', 'Douala', NULL, 'CLI-001');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-002', 'MORALE', 'CLINIQUE SAINTE-CLAIRE SA (Fictif)', 'M012600001002B', '+237 600 10 02 02', 'client02@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (3, 'Facturation', 'Rue Fictive 102', 'Mvan', 'Bafoussam', 'BP 2002', 'CLI-002');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (4, 'Livraison', 'Site Chantier 202', 'Makepe', 'Bafoussam', NULL, 'CLI-002');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-003', 'MORALE', 'SUPERMARCHE LE SOLEIL SARL (Fictif)', 'M012600001003C', '+237 600 10 03 03', 'client03@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (5, 'Facturation', 'Rue Fictive 103', 'Bonapriso', 'Garoua', 'BP 2003', 'CLI-003');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (6, 'Livraison', 'Site Chantier 203', 'Omnisports', 'Garoua', NULL, 'CLI-003');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-004', 'MORALE', 'HOTEL LES PALMIERS SA (Fictif)', 'M012600001004D', '+237 600 10 04 04', 'client04@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (7, 'Facturation', 'Rue Fictive 104', 'Biyem-Assi', 'Kribi', 'BP 2004', 'CLI-004');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (8, 'Livraison', 'Site Chantier 204', 'Essos', 'Kribi', NULL, 'CLI-004');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-005', 'MORALE', 'ATELIER MECANIQUE DU LITTORAL (Fictif)', 'M012600001005E', '+237 600 10 05 05', 'client05@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (9, 'Facturation', 'Rue Fictive 105', 'Logpom', 'Yaoundé', 'BP 2005', 'CLI-005');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (10, 'Livraison', 'Site Chantier 205', 'Bastos', 'Yaoundé', NULL, 'CLI-005');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-006', 'MORALE', 'GROUPE SCOLAIRE AVENIR (Fictif)', 'M012600001006F', '+237 600 10 06 06', 'client06@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (11, 'Facturation', 'Rue Fictive 106', 'Nlongkak', 'Douala', 'BP 2006', 'CLI-006');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (12, 'Livraison', 'Site Chantier 206', 'Akwa', 'Douala', NULL, 'CLI-006');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-007', 'MORALE', 'BOULANGERIE MODERNE SARL (Fictif)', 'M012600001007G', '+237 600 10 07 07', 'client07@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (13, 'Facturation', 'Rue Fictive 107', 'Mvan', 'Bafoussam', 'BP 2007', 'CLI-007');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (14, 'Livraison', 'Site Chantier 207', 'Makepe', 'Bafoussam', NULL, 'CLI-007');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-008', 'MORALE', 'AGENCE TELECOM RESEAU PLUS (Fictif)', 'M012600001008H', '+237 600 10 08 08', 'client08@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (15, 'Facturation', 'Rue Fictive 108', 'Bonapriso', 'Garoua', 'BP 2008', 'CLI-008');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (16, 'Livraison', 'Site Chantier 208', 'Omnisports', 'Garoua', NULL, 'CLI-008');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-009', 'MORALE', 'ENTREPOT LOGISTIQUE SUD (Fictif)', 'M012600001009J', '+237 600 10 09 09', 'client09@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (17, 'Facturation', 'Rue Fictive 109', 'Biyem-Assi', 'Kribi', 'BP 2009', 'CLI-009');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (18, 'Livraison', 'Site Chantier 209', 'Essos', 'Kribi', NULL, 'CLI-009');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-010', 'MORALE', 'PHARMACIE DE LESPOIR (Fictif)', 'M012600001010K', '+237 600 10 10 10', 'client10@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (19, 'Facturation', 'Rue Fictive 110', 'Logpom', 'Yaoundé', 'BP 2010', 'CLI-010');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (20, 'Livraison', 'Site Chantier 210', 'Bastos', 'Yaoundé', NULL, 'CLI-010');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-011', 'MORALE', 'IMPRIMERIE NATIONALE PRIVEE (Fictif)', 'M012600001011L', '+237 600 10 11 11', 'client11@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (21, 'Facturation', 'Rue Fictive 111', 'Nlongkak', 'Douala', 'BP 2011', 'CLI-011');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (22, 'Livraison', 'Site Chantier 211', 'Akwa', 'Douala', NULL, 'CLI-011');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-012', 'MORALE', 'CABINET ARCHITECTES ASSOCIES (Fictif)', 'M012600001012M', '+237 600 10 12 12', 'client12@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (23, 'Facturation', 'Rue Fictive 112', 'Mvan', 'Bafoussam', 'BP 2012', 'CLI-012');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (24, 'Livraison', 'Site Chantier 212', 'Makepe', 'Bafoussam', NULL, 'CLI-012');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-013', 'MORALE', 'COMPLEXE SPORTIF OLYMPIA (Fictif)', 'M012600001013N', '+237 600 10 13 13', 'client13@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (25, 'Facturation', 'Rue Fictive 113', 'Bonapriso', 'Garoua', 'BP 2013', 'CLI-013');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (26, 'Livraison', 'Site Chantier 213', 'Omnisports', 'Garoua', NULL, 'CLI-013');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-014', 'MORALE', 'USINE AGROALIMENTAIRE BETI (Fictif)', 'M012600001014P', '+237 600 10 14 14', 'client14@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (27, 'Facturation', 'Rue Fictive 114', 'Biyem-Assi', 'Kribi', 'BP 2014', 'CLI-014');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (28, 'Livraison', 'Site Chantier 214', 'Essos', 'Kribi', NULL, 'CLI-014');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-015', 'MORALE', 'GARAGE AUTO EXPRESS SARL (Fictif)', 'M012600001015Q', '+237 600 10 15 15', 'client15@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (29, 'Facturation', 'Rue Fictive 115', 'Logpom', 'Yaoundé', 'BP 2015', 'CLI-015');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (30, 'Livraison', 'Site Chantier 215', 'Bastos', 'Yaoundé', NULL, 'CLI-015');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-016', 'PHYSIQUE', 'M. KAMGA Robert (Fictif)', NULL, '+237 600 10 16 16', 'client16@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (31, 'Facturation', 'Rue Fictive 116', 'Nlongkak', 'Douala', 'BP 2016', 'CLI-016');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (32, 'Livraison', 'Site Chantier 216', 'Akwa', 'Douala', NULL, 'CLI-016');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-017', 'PHYSIQUE', 'Mme NGO BASSA Sylvie (Fictif)', NULL, '+237 600 10 17 17', 'client17@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (33, 'Facturation', 'Rue Fictive 117', 'Mvan', 'Bafoussam', 'BP 2017', 'CLI-017');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (34, 'Livraison', 'Site Chantier 217', 'Makepe', 'Bafoussam', NULL, 'CLI-017');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-018', 'PHYSIQUE', 'M. TCHOUA Samuel (Fictif)', NULL, '+237 600 10 18 18', 'client18@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (35, 'Facturation', 'Rue Fictive 118', 'Bonapriso', 'Garoua', 'BP 2018', 'CLI-018');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (36, 'Livraison', 'Site Chantier 218', 'Omnisports', 'Garoua', NULL, 'CLI-018');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-019', 'PHYSIQUE', 'Mme EYENGA Mireille (Fictif)', NULL, '+237 600 10 19 19', 'client19@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (37, 'Facturation', 'Rue Fictive 119', 'Biyem-Assi', 'Kribi', 'BP 2019', 'CLI-019');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (38, 'Livraison', 'Site Chantier 219', 'Essos', 'Kribi', NULL, 'CLI-019');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-020', 'PHYSIQUE', 'M. ABDOULAYE Oumarou (Fictif)', NULL, '+237 600 10 20 20', 'client20@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (39, 'Facturation', 'Rue Fictive 120', 'Logpom', 'Yaoundé', 'BP 2020', 'CLI-020');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (40, 'Livraison', 'Site Chantier 220', 'Bastos', 'Yaoundé', NULL, 'CLI-020');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-021', 'PHYSIQUE', 'M. NGUEMA Patrick (Fictif)', NULL, '+237 600 10 21 21', 'client21@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (41, 'Facturation', 'Rue Fictive 121', 'Nlongkak', 'Douala', 'BP 2021', 'CLI-021');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (42, 'Livraison', 'Site Chantier 221', 'Akwa', 'Douala', NULL, 'CLI-021');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-022', 'PHYSIQUE', 'Mme ATANGANA Beatrice (Fictif)', NULL, '+237 600 10 22 22', 'client22@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (43, 'Facturation', 'Rue Fictive 122', 'Mvan', 'Bafoussam', 'BP 2022', 'CLI-022');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (44, 'Livraison', 'Site Chantier 222', 'Makepe', 'Bafoussam', NULL, 'CLI-022');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-023', 'PHYSIQUE', 'M. FOTSO Emmanuel (Fictif)', NULL, '+237 600 10 23 23', 'client23@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (45, 'Facturation', 'Rue Fictive 123', 'Bonapriso', 'Garoua', 'BP 2023', 'CLI-023');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (46, 'Livraison', 'Site Chantier 223', 'Omnisports', 'Garoua', NULL, 'CLI-023');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-024', 'PHYSIQUE', 'Mme NKOMO Carine (Fictif)', NULL, '+237 600 10 24 24', 'client24@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (47, 'Facturation', 'Rue Fictive 124', 'Biyem-Assi', 'Kribi', 'BP 2024', 'CLI-024');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (48, 'Livraison', 'Site Chantier 224', 'Essos', 'Kribi', NULL, 'CLI-024');
INSERT INTO client (code_client, type_client, nom_client, niu_client, telephone, email, archive) VALUES ('CLI-025', 'PHYSIQUE', 'M. BIKOI Laurent (Fictif)', NULL, '+237 600 10 25 25', 'client25@clients-fictifs.example', FALSE);
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (49, 'Facturation', 'Rue Fictive 125', 'Logpom', 'Yaoundé', 'BP 2025', 'CLI-025');
INSERT INTO adresse (id_adresse, nature_adresse, rue, quartier, ville, boite_postale, code_client) VALUES (50, 'Livraison', 'Site Chantier 225', 'Bastos', 'Yaoundé', NULL, 'CLI-025');

-- 5. Catalogue d'articles (80 articles dont les 7 du cas de test CT-01)
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-001', 'Disjoncteur DPN 16A', 'Produit', 4500, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-002', 'Câble TH 2,5 mm²', 'Produit', 25000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-003', 'Interrupteur va-et-vient', 'Produit', 1500, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-004', 'Prise de courant 2P+T', 'Produit', 1500, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-005', 'Piquet de terre 2 m', 'Produit', 20000, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-006', 'Saignées et passage des gaines', 'Service', 10000, 'FAM-MOE', 'j');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-007', 'Pose des appareillages, câblage, mise en service', 'Service', 12500, 'FAM-MOE', 'j');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-008', 'Câble TH 1,5 mm² rouge', 'Produit', 18000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-009', 'Câble TH 1,5 mm² bleu', 'Produit', 18000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-010', 'Câble TH 4 mm² noir', 'Produit', 35000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-011', 'Câble TH 6 mm² vert/jaune', 'Produit', 48000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-012', 'Câble U1000 R2V 3G1,5 mm²', 'Produit', 42000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-013', 'Câble U1000 R2V 3G2,5 mm²', 'Produit', 65000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-014', 'Câble U1000 R2V 5G6 mm²', 'Produit', 145000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-015', 'Câble coaxial TV 17VATC', 'Produit', 22000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-016', 'Câble réseau RJ45 Cat6 UTP', 'Produit', 55000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-017', 'Gaine ICTA diamètre 20 mm', 'Produit', 12000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-018', 'Gaine ICTA diamètre 25 mm', 'Produit', 16000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-019', 'Câble souple H07RN-F 3G2,5', 'Produit', 70000, 'FAM-CAB', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-020', 'Interrupteur simple allumage encastré', 'Produit', 1200, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-021', 'Bouton poussoir lumineux', 'Produit', 2200, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-022', 'Double interrupteur va-et-vient', 'Produit', 2800, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-023', 'Prise de courant étanche IP55', 'Produit', 3500, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-024', 'Prise RJ45 murale Cat6', 'Produit', 4000, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-025', 'Prise TV-FM blindée', 'Produit', 3200, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-026', 'Boîte dencastrement poste simple', 'Produit', 350, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-027', 'Boîte de dérivation étanche 100x100', 'Produit', 1500, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-028', 'Sonnerie modulaire 230V', 'Produit', 6500, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-029', 'Télérupteur unipolaire 16A', 'Produit', 11500, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-030', 'Minuterie descalier modulaire', 'Produit', 14000, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-031', 'Contacteur jour/nuit 25A', 'Produit', 16500, 'FAM-APP', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-032', 'Disjoncteur DPN 10A', 'Produit', 4200, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-033', 'Disjoncteur DPN 20A', 'Produit', 4800, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-034', 'Disjoncteur DPN 32A', 'Produit', 5500, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-035', 'Interrupteur différentiel 40A 30mA Type AC', 'Produit', 24000, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-036', 'Interrupteur différentiel 63A 30mA Type A', 'Produit', 36000, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-037', 'Coffret électrique encastrable 2 rangées', 'Produit', 18500, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-038', 'Coffret électrique étanche 3 rangées', 'Produit', 29000, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-039', 'Peigne dalimentation horizontal 13 modules', 'Produit', 4500, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-040', 'Disjoncteur moteur magnétothermique 10-16A', 'Produit', 32000, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-041', 'Relais thermique de protection', 'Produit', 21000, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-042', 'Sectionneur porte-fusible 3P+N', 'Produit', 19500, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-043', 'Voyant lumineux modulaire LED', 'Produit', 3000, 'FAM-PRO', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-044', 'Réglette LED étanche 120 cm 36W', 'Produit', 9500, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-045', 'Dalle LED encastrable 60x60 40W', 'Produit', 14500, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-046', 'Projecteur LED extérieur 50W IP65', 'Produit', 16000, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-047', 'Projecteur LED industriel 150W', 'Produit', 45000, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-048', 'Hublot LED rond détecteur de mouvement', 'Produit', 11000, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-049', 'Bloc autonome déclairage de sécurité (BAES)', 'Produit', 26000, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-050', 'Spot LED orientable encastré 7W', 'Produit', 2500, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-051', 'Lampadaire solaire autonome 100W', 'Produit', 68000, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-052', 'Tube LED T8 150 cm 22W', 'Produit', 4500, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-053', 'Applique murale extérieure étanche', 'Produit', 12500, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-054', 'Détecteur de présence plafond 360°', 'Produit', 9000, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-055', 'Interrupteur crépusculaire modulaire', 'Produit', 15000, 'FAM-ECL', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-056', 'Barrette de coupure de terre', 'Produit', 6500, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-057', 'Câble cuivre nu 25 mm² (au mètre)', 'Produit', 4800, 'FAM-TER', 'ml');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-058', 'Regard de visite terre PVC 30x30', 'Produit', 8500, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-059', 'Parafoudre modulaire Type 2 20kA', 'Produit', 38000, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-060', 'Cosse bimétal 25 mm²', 'Produit', 1200, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-061', 'Grillage avertisseur vert (rouleau)', 'Produit', 9500, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-062', 'Tresse de masse cuivre étamé', 'Produit', 5500, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-063', 'Collecteur de terre principal 8 bornes', 'Produit', 7500, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-064', 'Piquet de terre acier cuivré 1,5 m', 'Produit', 14000, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-065', 'Clame de serrage piquet/câble', 'Produit', 2000, 'FAM-TER', 'U');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-066', 'Conducteur équipotentiel 6 mm²', 'Produit', 19000, 'FAM-TER', 'RQ');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-067', 'Mesure de résistance de terre (Telluromètre)', 'Service', 35000, 'FAM-TER', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-068', 'Étude et schémas unifilaires électriques', 'Service', 75000, 'FAM-MOE', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-069', 'Câblage armoire divisionnaire', 'Service', 45000, 'FAM-MOE', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-070', 'Dépannage et recherche de défaut disolement', 'Service', 15000, 'FAM-MOE', 'h');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-071', 'Maintenance préventive TGBT', 'Service', 85000, 'FAM-MOE', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-072', 'Installation groupe électrogène et inverseur', 'Service', 120000, 'FAM-MOE', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-073', 'Pose chemin de câbles métallique', 'Service', 3500, 'FAM-MOE', 'ml');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-074', 'Raccordement réseau informatique et baie', 'Service', 50000, 'FAM-MOE', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-075', 'Mise en conformité sécurité incendie BAES', 'Service', 40000, 'FAM-MOE', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-076', 'Essais diélectriques et thermographie infrarouge', 'Service', 65000, 'FAM-MOE', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-077', 'Formation exploitation installation électrique', 'Service', 55000, 'FAM-MOE', 'j');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-078', 'Assistance technique chantier', 'Service', 25000, 'FAM-MOE', 'j');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-079', 'Audit énergétique bâtiment tertiaire', 'Service', 150000, 'FAM-MOE', 'FF');
INSERT INTO article (ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite) VALUES ('ART-080', 'Coffret de chantier étanche 4 prises', 'Produit', 55000, 'FAM-PRO', 'U');

-- 6. Documents commerciaux : Devis (30), Factures (20) et Avoirs (2)
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (1, 'DEV-2026-0001', 'DEVIS', '2026-01-10 09:00:00', '2026-01-10', 'ACCEPTE', 2.00, 15300, FALSE, NULL, 2, 1, 'CLI-001', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (1, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (1, 'I - Fournitures électriques (CT-01)', 1, 1);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (1, 'Disjoncteur DPN 16A', 13, 1, 1, 4500, 1, 'ART-001');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (2, 'Câble TH 2,5 mm²', 9, 1, 1, 25000, 1, 'ART-002');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (3, 'Interrupteur va-et-vient', 23, 1, 1, 1500, 1, 'ART-003');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (4, 'Prise de courant 2P+T', 28, 1, 1, 1500, 1, 'ART-004');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (5, 'Piquet de terre 2 m', 4, 1, 1, 20000, 1, 'ART-005');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (2, 'II - Main-dœuvre et mise en service (CT-01)', 2, 1);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (6, 'Saignées et passage des gaines', 1, 5, 3, 10000, 2, 'ART-006');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (7, 'Pose des appareillages, câblage, mise en service', 1, 7, 2, 12500, 2, 'ART-007');

INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (2, 'DEV-2026-0002', 'DEVIS', '2026-01-16 10:15:00', '2026-01-16', 'ACCEPTE', 2.00, 0, FALSE, NULL, 4, 3, 'CLI-002', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (2, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (3, 'Fournitures et équipements', 1, 2);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (8, 'Pose des appareillages, câblage, mise en service', 4, 1, 1, 12500, 3, 'ART-007');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (9, 'Câble TH 1,5 mm² rouge', 4, 1, 1, 18000, 3, 'ART-008');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (4, 'Prestations et installation', 2, 2);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (10, 'Installation groupe électrogène et inverseur', 1, 2, 2, 120000, 4, 'ART-072');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (3, 'DEV-2026-0003', 'DEVIS', '2026-01-19 10:15:00', '2026-01-19', 'REFUSE', 2.00, 0, FALSE, NULL, 6, 5, 'CLI-003', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (3, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (5, 'Fournitures et équipements', 1, 3);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (11, 'Câble TH 4 mm² noir', 5, 1, 1, 35000, 5, 'ART-010');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (12, 'Câble TH 6 mm² vert/jaune', 5, 1, 1, 48000, 5, 'ART-011');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (6, 'Prestations et installation', 2, 3);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (13, 'Pose chemin de câbles métallique', 1, 2, 2, 3500, 6, 'ART-073');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (4, 'DEV-2026-0004', 'DEVIS', '2026-01-22 10:15:00', '2026-01-22', 'EXPIRE', 2.00, 0, FALSE, NULL, 8, 7, 'CLI-004', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (4, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (7, 'Fournitures et équipements', 1, 4);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (14, 'Câble U1000 R2V 3G2,5 mm²', 6, 1, 1, 65000, 7, 'ART-013');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (15, 'Câble U1000 R2V 5G6 mm²', 6, 1, 1, 145000, 7, 'ART-014');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (8, 'Prestations et installation', 2, 4);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (16, 'Raccordement réseau informatique et baie', 1, 2, 2, 50000, 8, 'ART-074');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (5, NULL, 'DEVIS', '2026-01-25 10:15:00', NULL, 'BROUILLON', 2.00, 0, FALSE, NULL, 10, 9, 'CLI-005', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (5, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (9, 'Fournitures et équipements', 1, 5);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (17, 'Câble réseau RJ45 Cat6 UTP', 2, 1, 1, 55000, 9, 'ART-016');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (18, 'Gaine ICTA diamètre 20 mm', 2, 1, 1, 12000, 9, 'ART-017');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (10, 'Prestations et installation', 2, 5);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (19, 'Mise en conformité sécurité incendie BAES', 1, 2, 2, 40000, 10, 'ART-075');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (6, 'DEV-2026-0006', 'DEVIS', '2026-01-28 10:15:00', '2026-01-28', 'ENVOYE', 2.00, 0, FALSE, NULL, 12, 11, 'CLI-006', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (6, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (11, 'Fournitures et équipements', 1, 6);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (20, 'Câble souple H07RN-F 3G2,5', 3, 1, 1, 70000, 11, 'ART-019');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (21, 'Interrupteur simple allumage encastré', 3, 1, 1, 1200, 11, 'ART-020');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (12, 'Prestations et installation', 2, 6);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (22, 'Essais diélectriques et thermographie infrarouge', 1, 2, 2, 65000, 12, 'ART-076');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (7, 'DEV-2026-0007', 'DEVIS', '2026-01-31 10:15:00', '2026-01-31', 'ACCEPTE', 2.00, 0, FALSE, NULL, 14, 13, 'CLI-007', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (7, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (13, 'Fournitures et équipements', 1, 7);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (23, 'Double interrupteur va-et-vient', 4, 1, 1, 2800, 13, 'ART-022');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (24, 'Prise de courant étanche IP55', 4, 1, 1, 3500, 13, 'ART-023');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (14, 'Prestations et installation', 2, 7);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (25, 'Formation exploitation installation électrique', 1, 2, 2, 55000, 14, 'ART-077');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (8, 'DEV-2026-0008', 'DEVIS', '2026-02-03 10:15:00', '2026-02-03', 'REFUSE', 2.00, 0, FALSE, NULL, 16, 15, 'CLI-008', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (8, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (15, 'Fournitures et équipements', 1, 8);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (26, 'Prise TV-FM blindée', 5, 1, 1, 3200, 15, 'ART-025');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (27, 'Boîte dencastrement poste simple', 5, 1, 1, 350, 15, 'ART-026');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (16, 'Prestations et installation', 2, 8);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (28, 'Assistance technique chantier', 1, 2, 2, 25000, 16, 'ART-078');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (9, 'DEV-2026-0009', 'DEVIS', '2026-02-06 10:15:00', '2026-02-06', 'EXPIRE', 2.00, 0, FALSE, NULL, 18, 17, 'CLI-009', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (9, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (17, 'Fournitures et équipements', 1, 9);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (29, 'Sonnerie modulaire 230V', 6, 1, 1, 6500, 17, 'ART-028');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (30, 'Télérupteur unipolaire 16A', 6, 1, 1, 11500, 17, 'ART-029');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (18, 'Prestations et installation', 2, 9);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (31, 'Audit énergétique bâtiment tertiaire', 1, 2, 2, 150000, 18, 'ART-079');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (10, NULL, 'DEVIS', '2026-02-09 10:15:00', NULL, 'BROUILLON', 2.00, 0, TRUE, 'Projet financé sur convention exonérée', 20, 19, 'CLI-010', 2, 'TVA-EXO');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (10, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (19, 'Fournitures et équipements', 1, 10);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (32, 'Contacteur jour/nuit 25A', 2, 1, 1, 16500, 19, 'ART-031');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (33, 'Disjoncteur DPN 10A', 2, 1, 1, 4200, 19, 'ART-032');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (20, 'Prestations et installation', 2, 10);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (34, 'Dépannage et recherche de défaut disolement', 1, 2, 2, 15000, 20, 'ART-070');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (11, 'DEV-2026-0011', 'DEVIS', '2026-02-12 10:15:00', '2026-02-12', 'ENVOYE', 2.00, 0, FALSE, NULL, 22, 21, 'CLI-011', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (11, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (21, 'Fournitures et équipements', 1, 11);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (35, 'Disjoncteur DPN 32A', 3, 1, 1, 5500, 21, 'ART-034');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (36, 'Interrupteur différentiel 40A 30mA Type AC', 3, 1, 1, 24000, 21, 'ART-035');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (22, 'Prestations et installation', 2, 11);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (37, 'Maintenance préventive TGBT', 1, 2, 2, 85000, 22, 'ART-071');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (12, 'DEV-2026-0012', 'DEVIS', '2026-02-15 10:15:00', '2026-02-15', 'ACCEPTE', 2.00, 0, FALSE, NULL, 24, 23, 'CLI-012', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (12, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (23, 'Fournitures et équipements', 1, 12);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (38, 'Coffret électrique encastrable 2 rangées', 4, 1, 1, 18500, 23, 'ART-037');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (39, 'Coffret électrique étanche 3 rangées', 4, 1, 1, 29000, 23, 'ART-038');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (24, 'Prestations et installation', 2, 12);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (40, 'Installation groupe électrogène et inverseur', 1, 2, 2, 120000, 24, 'ART-072');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (13, 'DEV-2026-0013', 'DEVIS', '2026-02-18 10:15:00', '2026-02-18', 'REFUSE', 2.00, 0, FALSE, NULL, 26, 25, 'CLI-013', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (13, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (25, 'Fournitures et équipements', 1, 13);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (41, 'Disjoncteur moteur magnétothermique 10-16A', 5, 1, 1, 32000, 25, 'ART-040');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (42, 'Relais thermique de protection', 5, 1, 1, 21000, 25, 'ART-041');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (26, 'Prestations et installation', 2, 13);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (43, 'Pose chemin de câbles métallique', 1, 2, 2, 3500, 26, 'ART-073');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (14, 'DEV-2026-0014', 'DEVIS', '2026-02-21 10:15:00', '2026-02-21', 'EXPIRE', 2.00, 0, FALSE, NULL, 28, 27, 'CLI-014', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (14, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (27, 'Fournitures et équipements', 1, 14);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (44, 'Voyant lumineux modulaire LED', 6, 1, 1, 3000, 27, 'ART-043');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (45, 'Réglette LED étanche 120 cm 36W', 6, 1, 1, 9500, 27, 'ART-044');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (28, 'Prestations et installation', 2, 14);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (46, 'Raccordement réseau informatique et baie', 1, 2, 2, 50000, 28, 'ART-074');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (15, NULL, 'DEVIS', '2026-02-24 10:15:00', NULL, 'BROUILLON', 2.00, 0, FALSE, NULL, 30, 29, 'CLI-015', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (15, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (29, 'Fournitures et équipements', 1, 15);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (47, 'Projecteur LED extérieur 50W IP65', 2, 1, 1, 16000, 29, 'ART-046');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (48, 'Projecteur LED industriel 150W', 2, 1, 1, 45000, 29, 'ART-047');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (30, 'Prestations et installation', 2, 15);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (49, 'Mise en conformité sécurité incendie BAES', 1, 2, 2, 40000, 30, 'ART-075');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (16, 'DEV-2026-0016', 'DEVIS', '2026-02-27 10:15:00', '2026-02-27', 'ENVOYE', 2.00, 0, FALSE, NULL, 32, 31, 'CLI-016', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (16, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (31, 'Fournitures et équipements', 1, 16);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (50, 'Bloc autonome déclairage de sécurité (BAES)', 3, 1, 1, 26000, 31, 'ART-049');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (51, 'Spot LED orientable encastré 7W', 3, 1, 1, 2500, 31, 'ART-050');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (32, 'Prestations et installation', 2, 16);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (52, 'Essais diélectriques et thermographie infrarouge', 1, 2, 2, 65000, 32, 'ART-076');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (17, 'DEV-2026-0017', 'DEVIS', '2026-03-02 10:15:00', '2026-03-02', 'ACCEPTE', 2.00, 0, FALSE, NULL, 34, 33, 'CLI-017', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (17, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (33, 'Fournitures et équipements', 1, 17);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (53, 'Tube LED T8 150 cm 22W', 4, 1, 1, 4500, 33, 'ART-052');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (54, 'Applique murale extérieure étanche', 4, 1, 1, 12500, 33, 'ART-053');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (34, 'Prestations et installation', 2, 17);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (55, 'Formation exploitation installation électrique', 1, 2, 2, 55000, 34, 'ART-077');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (18, 'DEV-2026-0018', 'DEVIS', '2026-03-05 10:15:00', '2026-03-05', 'REFUSE', 2.00, 0, FALSE, NULL, 36, 35, 'CLI-018', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (18, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (35, 'Fournitures et équipements', 1, 18);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (56, 'Interrupteur crépusculaire modulaire', 5, 1, 1, 15000, 35, 'ART-055');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (57, 'Barrette de coupure de terre', 5, 1, 1, 6500, 35, 'ART-056');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (36, 'Prestations et installation', 2, 18);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (58, 'Assistance technique chantier', 1, 2, 2, 25000, 36, 'ART-078');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (19, 'DEV-2026-0019', 'DEVIS', '2026-03-08 10:15:00', '2026-03-08', 'EXPIRE', 2.00, 0, FALSE, NULL, 38, 37, 'CLI-019', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (19, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (37, 'Fournitures et équipements', 1, 19);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (59, 'Regard de visite terre PVC 30x30', 6, 1, 1, 8500, 37, 'ART-058');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (60, 'Parafoudre modulaire Type 2 20kA', 6, 1, 1, 38000, 37, 'ART-059');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (38, 'Prestations et installation', 2, 19);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (61, 'Audit énergétique bâtiment tertiaire', 1, 2, 2, 150000, 38, 'ART-079');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (20, NULL, 'DEVIS', '2026-03-11 10:15:00', NULL, 'BROUILLON', 2.00, 0, TRUE, 'Projet financé sur convention exonérée', 40, 39, 'CLI-020', 2, 'TVA-EXO');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (20, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (39, 'Fournitures et équipements', 1, 20);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (62, 'Grillage avertisseur vert (rouleau)', 2, 1, 1, 9500, 39, 'ART-061');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (63, 'Tresse de masse cuivre étamé', 2, 1, 1, 5500, 39, 'ART-062');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (40, 'Prestations et installation', 2, 20);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (64, 'Dépannage et recherche de défaut disolement', 1, 2, 2, 15000, 40, 'ART-070');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (21, 'DEV-2026-0021', 'DEVIS', '2026-03-14 10:15:00', '2026-03-14', 'ENVOYE', 2.00, 0, FALSE, NULL, 42, 41, 'CLI-021', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (21, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (41, 'Fournitures et équipements', 1, 21);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (65, 'Piquet de terre acier cuivré 1,5 m', 3, 1, 1, 14000, 41, 'ART-064');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (66, 'Clame de serrage piquet/câble', 3, 1, 1, 2000, 41, 'ART-065');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (42, 'Prestations et installation', 2, 21);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (67, 'Maintenance préventive TGBT', 1, 2, 2, 85000, 42, 'ART-071');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (22, 'DEV-2026-0022', 'DEVIS', '2026-03-17 10:15:00', '2026-03-17', 'ACCEPTE', 2.00, 0, FALSE, NULL, 44, 43, 'CLI-022', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (22, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (43, 'Fournitures et équipements', 1, 22);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (68, 'Mesure de résistance de terre (Telluromètre)', 4, 1, 1, 35000, 43, 'ART-067');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (69, 'Étude et schémas unifilaires électriques', 4, 1, 1, 75000, 43, 'ART-068');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (44, 'Prestations et installation', 2, 22);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (70, 'Installation groupe électrogène et inverseur', 1, 2, 2, 120000, 44, 'ART-072');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (23, 'DEV-2026-0023', 'DEVIS', '2026-03-20 10:15:00', '2026-03-20', 'REFUSE', 2.00, 0, FALSE, NULL, 46, 45, 'CLI-023', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (23, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (45, 'Fournitures et équipements', 1, 23);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (71, 'Dépannage et recherche de défaut disolement', 5, 1, 1, 15000, 45, 'ART-070');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (72, 'Disjoncteur DPN 16A', 5, 1, 1, 4500, 45, 'ART-001');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (46, 'Prestations et installation', 2, 23);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (73, 'Pose chemin de câbles métallique', 1, 2, 2, 3500, 46, 'ART-073');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (24, 'DEV-2026-0024', 'DEVIS', '2026-03-23 10:15:00', '2026-03-23', 'EXPIRE', 2.00, 0, FALSE, NULL, 48, 47, 'CLI-024', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (24, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (47, 'Fournitures et équipements', 1, 24);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (74, 'Interrupteur va-et-vient', 6, 1, 1, 1500, 47, 'ART-003');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (75, 'Prise de courant 2P+T', 6, 1, 1, 1500, 47, 'ART-004');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (48, 'Prestations et installation', 2, 24);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (76, 'Raccordement réseau informatique et baie', 1, 2, 2, 50000, 48, 'ART-074');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (25, NULL, 'DEVIS', '2026-03-26 10:15:00', NULL, 'BROUILLON', 2.00, 0, FALSE, NULL, 50, 49, 'CLI-025', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (25, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (49, 'Fournitures et équipements', 1, 25);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (77, 'Saignées et passage des gaines', 2, 1, 1, 10000, 49, 'ART-006');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (78, 'Pose des appareillages, câblage, mise en service', 2, 1, 1, 12500, 49, 'ART-007');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (50, 'Prestations et installation', 2, 25);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (79, 'Mise en conformité sécurité incendie BAES', 1, 2, 2, 40000, 50, 'ART-075');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (26, 'DEV-2026-0026', 'DEVIS', '2026-03-29 10:15:00', '2026-03-29', 'ENVOYE', 2.00, 0, FALSE, NULL, 2, 1, 'CLI-001', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (26, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (51, 'Fournitures et équipements', 1, 26);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (80, 'Câble TH 1,5 mm² bleu', 3, 1, 1, 18000, 51, 'ART-009');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (81, 'Câble TH 4 mm² noir', 3, 1, 1, 35000, 51, 'ART-010');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (52, 'Prestations et installation', 2, 26);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (82, 'Essais diélectriques et thermographie infrarouge', 1, 2, 2, 65000, 52, 'ART-076');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (27, 'DEV-2026-0027', 'DEVIS', '2026-04-01 10:15:00', '2026-04-01', 'ACCEPTE', 2.00, 0, FALSE, NULL, 4, 3, 'CLI-002', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (27, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (53, 'Fournitures et équipements', 1, 27);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (83, 'Câble U1000 R2V 3G1,5 mm²', 4, 1, 1, 42000, 53, 'ART-012');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (84, 'Câble U1000 R2V 3G2,5 mm²', 4, 1, 1, 65000, 53, 'ART-013');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (54, 'Prestations et installation', 2, 27);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (85, 'Formation exploitation installation électrique', 1, 2, 2, 55000, 54, 'ART-077');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (28, 'DEV-2026-0028', 'DEVIS', '2026-04-04 10:15:00', '2026-04-04', 'REFUSE', 2.00, 0, FALSE, NULL, 6, 5, 'CLI-003', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (28, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (55, 'Fournitures et équipements', 1, 28);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (86, 'Câble coaxial TV 17VATC', 5, 1, 1, 22000, 55, 'ART-015');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (87, 'Câble réseau RJ45 Cat6 UTP', 5, 1, 1, 55000, 55, 'ART-016');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (56, 'Prestations et installation', 2, 28);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (88, 'Assistance technique chantier', 1, 2, 2, 25000, 56, 'ART-078');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (29, 'DEV-2026-0029', 'DEVIS', '2026-04-07 10:15:00', '2026-04-07', 'EXPIRE', 2.00, 0, FALSE, NULL, 8, 7, 'CLI-004', 2, 'TVA-STD');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (29, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (57, 'Fournitures et équipements', 1, 29);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (89, 'Gaine ICTA diamètre 25 mm', 6, 1, 1, 16000, 57, 'ART-018');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (90, 'Câble souple H07RN-F 3G2,5', 6, 1, 1, 70000, 57, 'ART-019');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (58, 'Prestations et installation', 2, 29);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (91, 'Audit énergétique bâtiment tertiaire', 1, 2, 2, 150000, 58, 'ART-079');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (30, NULL, 'DEVIS', '2026-04-10 10:15:00', NULL, 'BROUILLON', 2.00, 0, TRUE, 'Projet financé sur convention exonérée', 10, 9, 'CLI-005', 2, 'TVA-EXO');
INSERT INTO devis (id_document, duree_validite_jours) VALUES (30, 30);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (59, 'Fournitures et équipements', 1, 30);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (92, 'Bouton poussoir lumineux', 2, 1, 1, 2200, 59, 'ART-021');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (93, 'Double interrupteur va-et-vient', 2, 1, 1, 2800, 59, 'ART-022');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (60, 'Prestations et installation', 2, 30);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (94, 'Dépannage et recherche de défaut disolement', 1, 2, 2, 15000, 60, 'ART-070');

-- Factures (20)
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (31, 'FAC-2026-0001', 'FACTURE', '2026-01-15 14:00:00', '2026-01-15', 'PAYEE', 2.00, 15300, FALSE, NULL, 2, 1, 'CLI-001', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (31, '2026-02-14', 1);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (61, 'I - Fournitures électriques (CT-01)', 1, 31);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (95, 'Disjoncteur DPN 16A', 13, 1, 1, 4500, 61, 'ART-001');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (96, 'Câble TH 2,5 mm²', 9, 1, 1, 25000, 61, 'ART-002');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (97, 'Interrupteur va-et-vient', 23, 1, 1, 1500, 61, 'ART-003');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (98, 'Prise de courant 2P+T', 28, 1, 1, 1500, 61, 'ART-004');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (99, 'Piquet de terre 2 m', 4, 1, 1, 20000, 61, 'ART-005');
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (62, 'II - Main-dœuvre et mise en service (CT-01)', 2, 31);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (100, 'Saignées et passage des gaines', 1, 5, 3, 10000, 62, 'ART-006');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (101, 'Pose des appareillages, câblage, mise en service', 1, 7, 2, 12500, 62, 'ART-007');

INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (32, 'FAC-2026-0002', 'FACTURE', '2026-02-09 11:00:00', '2026-02-09', 'PAYEE', 2.00, 0, FALSE, NULL, 4, 3, 'CLI-002', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (32, '2026-03-11', 7);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (63, 'Fournitures et prestations facturées', 1, 32);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (102, 'Câble TH 1,5 mm² bleu', 4, 1, 1, 18000, 63, 'ART-009');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (103, 'Installation groupe électrogène et inverseur', 1, 1, 1, 120000, 63, 'ART-072');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (33, 'FAC-2026-0003', 'FACTURE', '2026-02-13 11:00:00', '2026-02-13', 'PARTIELLEMENT_PAYEE', 2.00, 0, FALSE, NULL, 6, 5, 'CLI-003', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (33, '2026-03-15', 12);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (64, 'Fournitures et prestations facturées', 1, 33);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (104, 'Câble U1000 R2V 3G2,5 mm²', 5, 1, 1, 65000, 64, 'ART-013');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (105, 'Pose chemin de câbles métallique', 1, 1, 1, 3500, 64, 'ART-073');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (34, 'FAC-2026-0004', 'FACTURE', '2026-02-17 11:00:00', '2026-02-17', 'EMISE', 2.00, 0, FALSE, NULL, 8, 7, 'CLI-004', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (34, '2026-03-19', 17);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (65, 'Fournitures et prestations facturées', 1, 34);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (106, 'Gaine ICTA diamètre 20 mm', 2, 1, 1, 12000, 65, 'ART-017');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (107, 'Raccordement réseau informatique et baie', 1, 1, 1, 50000, 65, 'ART-074');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (35, 'FAC-2026-0005', 'FACTURE', '2026-02-21 11:00:00', '2026-02-21', 'EMISE', 2.00, 0, FALSE, NULL, 10, 9, 'CLI-005', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (35, '2026-03-23', 22);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (66, 'Fournitures et prestations facturées', 1, 35);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (108, 'Bouton poussoir lumineux', 3, 1, 1, 2200, 66, 'ART-021');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (109, 'Mise en conformité sécurité incendie BAES', 1, 1, 1, 40000, 66, 'ART-075');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (36, 'FAC-2026-0006', 'FACTURE', '2026-02-25 11:00:00', '2026-02-25', 'PAYEE', 2.00, 0, FALSE, NULL, 12, 11, 'CLI-006', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (36, '2026-03-27', 27);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (67, 'Fournitures et prestations facturées', 1, 36);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (110, 'Prise TV-FM blindée', 4, 1, 1, 3200, 67, 'ART-025');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (111, 'Essais diélectriques et thermographie infrarouge', 1, 1, 1, 65000, 67, 'ART-076');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (37, 'FAC-2026-0007', 'FACTURE', '2026-03-01 11:00:00', '2026-03-01', 'PARTIELLEMENT_PAYEE', 2.00, 0, FALSE, NULL, 14, 13, 'CLI-007', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (37, '2026-03-31', 1);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (68, 'Fournitures et prestations facturées', 1, 37);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (112, 'Télérupteur unipolaire 16A', 5, 1, 1, 11500, 68, 'ART-029');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (113, 'Formation exploitation installation électrique', 1, 1, 1, 55000, 68, 'ART-077');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (38, 'FAC-2026-0008', 'FACTURE', '2026-03-05 11:00:00', '2026-03-05', 'EMISE', 2.00, 0, FALSE, NULL, 16, 15, 'CLI-008', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (38, '2026-04-04', 2);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (69, 'Fournitures et prestations facturées', 1, 38);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (114, 'Disjoncteur DPN 20A', 2, 1, 1, 4800, 69, 'ART-033');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (115, 'Assistance technique chantier', 1, 1, 1, 25000, 69, 'ART-078');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (39, 'FAC-2026-0009', 'FACTURE', '2026-03-09 11:00:00', '2026-03-09', 'EMISE', 2.00, 0, FALSE, NULL, 18, 17, 'CLI-009', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (39, '2026-04-08', 7);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (70, 'Fournitures et prestations facturées', 1, 39);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (116, 'Coffret électrique encastrable 2 rangées', 3, 1, 1, 18500, 70, 'ART-037');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (117, 'Audit énergétique bâtiment tertiaire', 1, 1, 1, 150000, 70, 'ART-079');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (40, 'FAC-2026-0010', 'FACTURE', '2026-03-13 11:00:00', '2026-03-13', 'PAYEE', 2.00, 0, FALSE, NULL, 20, 19, 'CLI-010', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (40, '2026-04-12', 12);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (71, 'Fournitures et prestations facturées', 1, 40);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (118, 'Relais thermique de protection', 4, 1, 1, 21000, 71, 'ART-041');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (119, 'Dépannage et recherche de défaut disolement', 1, 1, 1, 15000, 71, 'ART-070');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (41, 'FAC-2026-0011', 'FACTURE', '2026-03-17 11:00:00', '2026-03-17', 'PARTIELLEMENT_PAYEE', 2.00, 0, FALSE, NULL, 22, 21, 'CLI-011', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (41, '2026-04-16', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (72, 'Fournitures et prestations facturées', 1, 41);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (120, 'Dalle LED encastrable 60x60 40W', 5, 1, 1, 14500, 72, 'ART-045');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (121, 'Maintenance préventive TGBT', 1, 1, 1, 85000, 72, 'ART-071');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (42, 'FAC-2026-0012', 'FACTURE', '2026-03-21 11:00:00', '2026-03-21', 'EMISE', 2.00, 0, FALSE, NULL, 24, 23, 'CLI-012', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (42, '2026-04-20', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (73, 'Fournitures et prestations facturées', 1, 42);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (122, 'Bloc autonome déclairage de sécurité (BAES)', 2, 1, 1, 26000, 73, 'ART-049');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (123, 'Installation groupe électrogène et inverseur', 1, 1, 1, 120000, 73, 'ART-072');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (43, 'FAC-2026-0013', 'FACTURE', '2026-03-25 11:00:00', '2026-03-25', 'EMISE', 2.00, 0, FALSE, NULL, 26, 25, 'CLI-013', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (43, '2026-04-24', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (74, 'Fournitures et prestations facturées', 1, 43);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (124, 'Applique murale extérieure étanche', 3, 1, 1, 12500, 74, 'ART-053');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (125, 'Pose chemin de câbles métallique', 1, 1, 1, 3500, 74, 'ART-073');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (44, 'FAC-2026-0014', 'FACTURE', '2026-03-29 11:00:00', '2026-03-29', 'PAYEE', 2.00, 0, FALSE, NULL, 28, 27, 'CLI-014', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (44, '2026-04-28', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (75, 'Fournitures et prestations facturées', 1, 44);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (126, 'Câble cuivre nu 25 mm² (au mètre)', 4, 1, 1, 4800, 75, 'ART-057');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (127, 'Raccordement réseau informatique et baie', 1, 1, 1, 50000, 75, 'ART-074');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (45, 'FAC-2026-0015', 'FACTURE', '2026-04-02 11:00:00', '2026-04-02', 'PARTIELLEMENT_PAYEE', 2.00, 0, FALSE, NULL, 30, 29, 'CLI-015', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (45, '2026-05-02', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (76, 'Fournitures et prestations facturées', 1, 45);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (128, 'Grillage avertisseur vert (rouleau)', 5, 1, 1, 9500, 76, 'ART-061');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (129, 'Mise en conformité sécurité incendie BAES', 1, 1, 1, 40000, 76, 'ART-075');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (46, 'FAC-2026-0016', 'FACTURE', '2026-04-06 11:00:00', '2026-04-06', 'EMISE', 2.00, 0, FALSE, NULL, 32, 31, 'CLI-016', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (46, '2026-05-06', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (77, 'Fournitures et prestations facturées', 1, 46);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (130, 'Clame de serrage piquet/câble', 2, 1, 1, 2000, 77, 'ART-065');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (131, 'Essais diélectriques et thermographie infrarouge', 1, 1, 1, 65000, 77, 'ART-076');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (47, 'FAC-2026-0017', 'FACTURE', '2026-04-10 11:00:00', '2026-04-10', 'EMISE', 2.00, 0, FALSE, NULL, 34, 33, 'CLI-017', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (47, '2026-05-10', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (78, 'Fournitures et prestations facturées', 1, 47);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (132, 'Câblage armoire divisionnaire', 3, 1, 1, 45000, 78, 'ART-069');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (133, 'Formation exploitation installation électrique', 1, 1, 1, 55000, 78, 'ART-077');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (48, 'FAC-2026-0018', 'FACTURE', '2026-04-14 11:00:00', '2026-04-14', 'PAYEE', 2.00, 0, FALSE, NULL, 36, 35, 'CLI-018', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (48, '2026-05-14', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (79, 'Fournitures et prestations facturées', 1, 48);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (134, 'Interrupteur va-et-vient', 4, 1, 1, 1500, 79, 'ART-003');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (135, 'Assistance technique chantier', 1, 1, 1, 25000, 79, 'ART-078');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (49, 'FAC-2026-0019', 'FACTURE', '2026-04-18 11:00:00', '2026-04-18', 'PARTIELLEMENT_PAYEE', 2.00, 0, FALSE, NULL, 38, 37, 'CLI-019', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (49, '2026-05-18', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (80, 'Fournitures et prestations facturées', 1, 49);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (136, 'Pose des appareillages, câblage, mise en service', 5, 1, 1, 12500, 80, 'ART-007');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (137, 'Audit énergétique bâtiment tertiaire', 1, 1, 1, 150000, 80, 'ART-079');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (50, 'FAC-2026-0020', 'FACTURE', '2026-04-22 11:00:00', '2026-04-22', 'EMISE', 2.00, 0, FALSE, NULL, 40, 39, 'CLI-020', 3, 'TVA-STD');
INSERT INTO facture (id_document, date_echeance, id_devis) VALUES (50, '2026-05-22', NULL);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (81, 'Fournitures et prestations facturées', 1, 50);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (138, 'Câble TH 6 mm² vert/jaune', 2, 1, 1, 48000, 81, 'ART-011');
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (139, 'Dépannage et recherche de défaut disolement', 1, 1, 1, 15000, 81, 'ART-070');

-- Avoirs (2) liés à des factures émises
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (51, 'AV-2026-0001', 'AVOIR', '2026-04-11 16:00:00', '2026-04-11', 'VALIDE', 0, 0, FALSE, NULL, 8, 7, 'CLI-004', 3, 'TVA-STD');
INSERT INTO avoir (id_document, motif_avoir, id_facture) VALUES (51, 'Retour matériel non utilisé sur chantier', 34);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (82, 'Articles retournés', 1, 51);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (140, 'Disjoncteur DPN 16A (Retour)', 2, 1, 1, 4500, 82, 'ART-001');
INSERT INTO document (id_document, numero, type_document, date_creation, date_emission, statut, taux_remise, montant_remise, exonere, motif_exoneration, id_adresse_livraison, id_adresse_facturation, code_client, id_utilisateur, code_taux) VALUES (52, 'AV-2026-0002', 'AVOIR', '2026-04-12 16:00:00', '2026-04-12', 'VALIDE', 0, 0, FALSE, NULL, 16, 15, 'CLI-008', 3, 'TVA-STD');
INSERT INTO avoir (id_document, motif_avoir, id_facture) VALUES (52, 'Retour matériel non utilisé sur chantier', 38);
INSERT INTO section (num_section, titre_section, ordre_affichage, id_document) VALUES (83, 'Articles retournés', 1, 52);
INSERT INTO ligne (num_ligne, libelle_ligne, quantite, nb_jours, nb_personnes, pu_applique_ht, num_section, ref_article) VALUES (141, 'Disjoncteur DPN 16A (Retour)', 2, 1, 1, 4500, 83, 'ART-001');

-- 7. Règlements financiers (25 règlements, montants entiers FCFA)
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0001', '2026-01-16', 500000, 'Virement bancaire', 'VIR-BFC-2026-001', 31);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0002', '2026-02-10', 394017, 'Mobile Money (OM/MOMO)', 'MOMO-2026-8841', 31);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0003', '2026-02-14', 114480, 'Espèces', 'REF-PAY-0003', 32);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0004', '2026-03-01', 114480, 'Virement bancaire', 'REF-PAY-0004', 32);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0005', '2026-02-20', 156695, 'Mobile Money (OM/MOMO)', 'REF-PAY-0005', 33);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0006', '2026-03-02', 46388, 'Chèque bancaire', 'REF-PAY-0006', 36);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0007', '2026-03-17', 46388, 'Espèces', 'REF-PAY-0007', 36);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0008', '2026-03-08', 53663, 'Virement bancaire', 'REF-PAY-0008', 37);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0009', '2026-03-18', 59029, 'Mobile Money (OM/MOMO)', 'REF-PAY-0009', 40);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0010', '2026-04-02', 59029, 'Chèque bancaire', 'REF-PAY-0010', 40);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0011', '2026-03-24', 75128, 'Espèces', 'REF-PAY-0011', 41);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0012', '2026-04-03', 41261, 'Virement bancaire', 'REF-PAY-0012', 44);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0013', '2026-04-18', 41261, 'Mobile Money (OM/MOMO)', 'REF-PAY-0013', 44);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0014', '2026-04-09', 41738, 'Chèque bancaire', 'REF-PAY-0014', 45);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0015', '2026-04-19', 18484, 'Espèces', 'REF-PAY-0015', 48);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0016', '2026-05-04', 18484, 'Virement bancaire', 'REF-PAY-0016', 48);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0017', '2026-04-25', 101363, 'Mobile Money (OM/MOMO)', 'REF-PAY-0017', 49);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0018', '2026-04-15', 10000, 'Espèces', 'REF-COMP-0018', 33);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0019', '2026-04-15', 10000, 'Espèces', 'REF-COMP-0019', 33);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0020', '2026-04-15', 10000, 'Espèces', 'REF-COMP-0020', 33);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0021', '2026-04-15', 10000, 'Espèces', 'REF-COMP-0021', 33);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0022', '2026-04-15', 10000, 'Espèces', 'REF-COMP-0022', 33);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0023', '2026-04-15', 10000, 'Espèces', 'REF-COMP-0023', 33);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0024', '2026-04-15', 10000, 'Espèces', 'REF-COMP-0024', 33);
INSERT INTO reglement (num_reglement, date_reglement, montant, mode_paiement, reference_paiement, id_facture) VALUES ('REG-2026-0025', '2026-04-15', 10000, 'Espèces', 'REF-COMP-0025', 33);

-- 8. Journal d'audit
INSERT INTO journal (action, table_cible, id_cible, detail, id_utilisateur) VALUES ('CREATION_DEVIS', 'document', '1', 'Création devis DEV-2026-0001 (CT-01)', 2);
INSERT INTO journal (action, table_cible, id_cible, detail, id_utilisateur) VALUES ('CONVERSION_FACTURE', 'document', '31', 'Transformation DEV-2026-0001 en FAC-2026-0001', 3);
INSERT INTO journal (action, table_cible, id_cible, detail, id_utilisateur) VALUES ('ENREGISTREMENT_REGLEMENT', 'reglement', 'REG-2026-0002', 'Solde complet facture FAC-2026-0001 (894 017 FCFA)', 3);

-- 9. Resynchronisation des séquences et des compteurs annuels
SELECT setval(pg_get_serial_sequence('entreprise', 'id_entreprise'), COALESCE(MAX(id_entreprise), 1)) FROM entreprise;
SELECT setval(pg_get_serial_sequence('utilisateur', 'id_utilisateur'), COALESCE(MAX(id_utilisateur), 1)) FROM utilisateur;
SELECT setval(pg_get_serial_sequence('adresse', 'id_adresse'), COALESCE(MAX(id_adresse), 1)) FROM adresse;
SELECT setval(pg_get_serial_sequence('document', 'id_document'), COALESCE(MAX(id_document), 1)) FROM document;
SELECT setval(pg_get_serial_sequence('section', 'num_section'), COALESCE(MAX(num_section), 1)) FROM section;
SELECT setval(pg_get_serial_sequence('ligne', 'num_ligne'), COALESCE(MAX(num_ligne), 1)) FROM ligne;

INSERT INTO compteur (type_document, annee, dernier_numero) VALUES
    ('DEVIS',   2026, 29),
    ('FACTURE', 2026, 20),
    ('AVOIR',   2026, 2)
ON CONFLICT (type_document, annee)
DO UPDATE SET dernier_numero = GREATEST(compteur.dernier_numero, EXCLUDED.dernier_numero);

COMMIT;

-- ============================================================================
-- Tests négatifs CT-03 (à exécuter APRÈS COMMIT; du chargement)
-- ============================================================================

-- Cas A : rejet prix_catalogue_ht = 0 (attendu : SQLSTATE 23514)
BEGIN;
INSERT INTO article (
    ref_article, designation, nature_article, prix_catalogue_ht, code_famille, code_unite
) VALUES (
    'ART-TEST-03-PRIX0', 'Article test prix nul CT-03', 'Produit', 0,
    (SELECT code_famille FROM famille LIMIT 1),
    (SELECT code_unite   FROM unite   LIMIT 1)
);
ROLLBACK;

-- Cas B : rejet quantite = -2 (attendu : SQLSTATE 23514)
BEGIN;
INSERT INTO ligne (
    libelle_ligne, quantite, pu_applique_ht, num_section, ref_article
) VALUES (
    'Ligne test quantité négative CT-03', -2, 1000,
    (SELECT num_section FROM section LIMIT 1),
    (SELECT ref_article FROM article LIMIT 1)
);
ROLLBACK;