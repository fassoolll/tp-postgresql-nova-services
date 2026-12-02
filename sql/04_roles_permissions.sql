-- TP2 Nova Services — Rôles et permissions (sans mots de passe)
-- Formateur : Mohammad Jabbari — Étudiant : Fazuldine Moustoifa
-- À exécuter avec nova_admin, dans la base nova_services, une seule fois.

-- Groupes (NOLOGIN)
CREATE ROLE nova_lecture NOLOGIN;
CREATE ROLE nova_application NOLOGIN;

-- Comptes (LOGIN) — mots de passe définis ensuite dans pgAdmin
CREATE ROLE alice_analyste LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
CREATE ROLE nova_app       LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;

-- Appartenances
GRANT nova_lecture     TO alice_analyste;
GRANT nova_application TO nova_app;

-- Retrait des droits implicites de PUBLIC
REVOKE ALL PRIVILEGES ON DATABASE nova_services FROM PUBLIC;
REVOKE ALL PRIVILEGES ON SCHEMA ventes FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA ventes FROM PUBLIC;

-- Accès à la base et au schéma
GRANT CONNECT ON DATABASE nova_services TO nova_lecture, nova_application;
GRANT USAGE   ON SCHEMA ventes          TO nova_lecture, nova_application;

-- Consultation des quatre tables métier
GRANT SELECT ON TABLE ventes.clients, ventes.produits, ventes.commandes, ventes.lignes_commande
    TO nova_lecture, nova_application;

-- Insertions de l'application (pas de produits)
GRANT INSERT ON TABLE ventes.clients, ventes.commandes, ventes.lignes_commande
    TO nova_application;

-- Modifications limitées à certaines colonnes
GRANT UPDATE (stock)  ON TABLE ventes.produits  TO nova_application;
GRANT UPDATE (statut) ON TABLE ventes.commandes TO nova_application;
