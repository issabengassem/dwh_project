-- =====================================================================
--  Atlas Distribution - Entrepôt de données (schéma en étoile)
--  Script de création à exécuter dans MySQL Workbench (Séance 2)
-- =====================================================================

DROP DATABASE IF EXISTS dwh_atlas;
CREATE DATABASE dwh_atlas CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE dwh_atlas;

-- ---------------------------------------------------------------------
-- Dimension DATE : une ligne par jour (clé intelligente AAAAMMJJ)
-- ---------------------------------------------------------------------
CREATE TABLE dim_date (
  id_date        INT          NOT NULL PRIMARY KEY,   -- ex. 20250314
  date_complete  DATE         NOT NULL UNIQUE,
  jour           TINYINT      NOT NULL,
  mois           TINYINT      NOT NULL,
  nom_mois       VARCHAR(10)  NOT NULL,
  trimestre      VARCHAR(2)   NOT NULL,               -- T1..T4
  annee          SMALLINT     NOT NULL,
  num_jour_semaine TINYINT    NOT NULL,               -- 1 = dimanche ... 7 = samedi
  nom_jour       VARCHAR(10)  NOT NULL,
  weekend        VARCHAR(3)   NOT NULL                -- Oui / Non
);

-- ---------------------------------------------------------------------
-- Dimension MAGASIN
-- ---------------------------------------------------------------------
CREATE TABLE dim_magasin (
  id_magasin     INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,  -- clé de substitution
  code_magasin   VARCHAR(5)   NOT NULL UNIQUE,                      -- clé métier (source)
  nom_magasin    VARCHAR(60)  NOT NULL,
  ville          VARCHAR(40)  NOT NULL,
  region         VARCHAR(40)  NOT NULL,
  format         VARCHAR(10)  NOT NULL,
  surface_m2     INT,
  date_ouverture DATE,
  latitude       DECIMAL(9,6),
  longitude      DECIMAL(9,6)
);

-- ---------------------------------------------------------------------
-- Dimension PRODUIT (dénormalisée : famille et rayon intégrés)
-- ---------------------------------------------------------------------
CREATE TABLE dim_produit (
  id_produit     INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  code_produit   VARCHAR(6)   NOT NULL UNIQUE,
  libelle        VARCHAR(80)  NOT NULL,
  marque         VARCHAR(30),
  famille        VARCHAR(40)  NOT NULL,
  rayon          VARCHAR(30)  NOT NULL,
  prix_achat_ht  DECIMAL(10,2) NOT NULL,
  prix_vente_ttc DECIMAL(10,2) NOT NULL
);

-- ---------------------------------------------------------------------
-- Dimension CLIENT
-- ---------------------------------------------------------------------
CREATE TABLE dim_client (
  id_client      INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  code_client    VARCHAR(8)   NOT NULL UNIQUE,
  nom_complet    VARCHAR(80)  NOT NULL,
  sexe           CHAR(1)      NOT NULL,
  date_naissance DATE,
  age            INT,
  tranche_age    VARCHAR(20),
  ville          VARCHAR(40),
  segment        VARCHAR(10),
  date_inscription DATE
);

-- ---------------------------------------------------------------------
-- Table de faits VENTES : grain = une ligne de ticket de caisse
-- ---------------------------------------------------------------------
CREATE TABLE fait_ventes (
  id_vente        BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
  id_date         INT          NOT NULL,
  id_magasin      INT          NOT NULL,
  id_produit      INT          NOT NULL,
  id_client       INT          NOT NULL,
  num_ticket      VARCHAR(12)  NOT NULL,     -- dimension dégénérée
  quantite        INT          NOT NULL,
  montant_brut    DECIMAL(12,2) NOT NULL,
  montant_remise  DECIMAL(12,2) NOT NULL,
  chiffre_affaires DECIMAL(12,2) NOT NULL,
  cout_achat      DECIMAL(12,2) NOT NULL,
  marge           DECIMAL(12,2) NOT NULL,
  INDEX ix_fv_date (id_date),
  INDEX ix_fv_magasin (id_magasin),
  INDEX ix_fv_produit (id_produit),
  INDEX ix_fv_client (id_client)
-- Remarque : pas de contrainte FOREIGN KEY physique. C'est l'ETL (étapes de
-- recherche de clés) qui garantit l'intégrité, ce qui permet de vider et
-- recharger les tables librement (option « Truncate table » de PDI).
);
