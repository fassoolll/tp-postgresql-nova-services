-- TP1 Nova Services — Requêtes réalisées pendant le TP
-- Formateur : Mohammad Jabbari — Étudiant : Fazuldine Moustoifa
-- Dans pgAdmin : sélectionner une requête avant de l'exécuter.

-- ===== Étape 4 : vérifier la base active =====
SELECT current_database() AS base_actuelle,
       current_user       AS utilisateur,
       version()          AS version_postgresql;

-- ===== Étape 7 : consulter les données =====
-- 7.1 Clients
SELECT id, nom, email, ville
FROM ventes.clients
ORDER BY id;

-- 7.2 Clients de Bordeaux
SELECT nom, email
FROM ventes.clients
WHERE ville = 'Bordeaux'
ORDER BY nom;

-- 7.3 Produits du plus cher au moins cher
SELECT nom, prix, stock
FROM ventes.produits
ORDER BY prix DESC;

-- 7.4 Commandes avec le nom du client
SELECT co.id AS numero_commande, cl.nom AS client, co.date_commande, co.statut
FROM ventes.commandes AS co
JOIN ventes.clients AS cl ON cl.id = co.client_id
ORDER BY co.id;

-- 7.5 Montant de chaque commande
SELECT co.id AS numero_commande,
       cl.nom AS client,
       SUM(lc.quantite * lc.prix_unitaire) AS montant
FROM ventes.commandes AS co
JOIN ventes.clients AS cl ON cl.id = co.client_id
JOIN ventes.lignes_commande AS lc ON lc.commande_id = co.id
GROUP BY co.id, cl.nom
ORDER BY co.id;

-- Mini-exercice : produits dont le stock est inférieur à 35
-- Attendu : Ecran 24 pouces (25) et Station USB-C (30)
SELECT nom, stock
FROM ventes.produits
WHERE stock < 35
ORDER BY stock;

-- ===== Étape 8 : ajouter un client et une commande =====
INSERT INTO ventes.clients (nom, email, ville)
VALUES ('Farid Moreau', 'farid@example.com', 'Toulouse')
RETURNING id, nom, email;

INSERT INTO ventes.commandes (client_id, statut)
SELECT id, 'en_attente'
FROM ventes.clients
WHERE email = 'farid@example.com'
RETURNING id, client_id, statut;

SELECT co.id, cl.nom, co.statut
FROM ventes.commandes AS co
JOIN ventes.clients AS cl ON cl.id = co.client_id
WHERE cl.email = 'farid@example.com';

-- Mini-exercice : ajouter 2 claviers à la commande de Farid
-- (identifiants retrouvés par sous-requêtes, sans supposer leur valeur)
INSERT INTO ventes.lignes_commande (commande_id, produit_id, quantite, prix_unitaire)
VALUES (
    (SELECT co.id FROM ventes.commandes AS co
       JOIN ventes.clients AS cl ON cl.id = co.client_id
      WHERE cl.email = 'farid@example.com'),
    (SELECT id FROM ventes.produits WHERE nom = 'Clavier'),
    2,
    49.90
);
-- Relancer la requête 7.5 : attendu 99.80 pour la commande de Farid Moreau

-- ===== Étape 9 : tests d'intégrité (erreurs attendues, Auto-commit activé, un par un) =====
-- 9.1 Prix négatif -> produits_prix_positif
INSERT INTO ventes.produits (nom, prix, stock)
VALUES ('Produit incorrect', -10.00, 5);

-- 9.2 Email déjà utilisé -> clients_email_unique
INSERT INTO ventes.clients (nom, email, ville)
VALUES ('Autre Alice', 'alice@example.com', 'Lille');

-- 9.3 Client inexistant -> commandes_client_fk
INSERT INTO ventes.commandes (client_id, statut)
VALUES (999999, 'en_attente');

-- 9.4 Suppression d'un client ayant des commandes -> commandes_client_fk
DELETE FROM ventes.clients
WHERE email = 'alice@example.com';

-- ===== Étape 10 : annuler une modification =====
SELECT nom, stock FROM ventes.produits WHERE nom = 'Clavier';   -- 40

BEGIN;
UPDATE ventes.produits SET stock = stock - 2 WHERE nom = 'Clavier';
SELECT nom, stock FROM ventes.produits WHERE nom = 'Clavier';   -- 38 dans la transaction
ROLLBACK;

SELECT nom, stock FROM ventes.produits WHERE nom = 'Clavier';   -- revenu à 40

-- ===== Étape 11 : contrôles d'administration =====
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema = 'ventes' AND table_type = 'BASE TABLE'
ORDER BY table_name;

SELECT current_database() AS base,
       pg_size_pretty(pg_database_size(current_database())) AS taille;

SELECT relname AS table_nom,
       pg_size_pretty(pg_total_relation_size(relid)) AS taille_totale
FROM pg_stat_user_tables
WHERE schemaname = 'ventes'
ORDER BY pg_total_relation_size(relid) DESC;

-- ===== Étape 12 : persistance =====
SELECT COUNT(*) AS nombre_clients FROM ventes.clients;   -- avant et après docker compose down / up -d
