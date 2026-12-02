# TP PostgreSQL — Nova Services

Travaux pratiques du module **Administration et optimisation des données** (EPSI Bordeaux, Bachelor 3 « Administrateur systèmes, réseaux et bases de données », 2026–2027 — formateur : Mohammad Jabbari).

Cas d'entreprise : **Nova Services**, qui centralise ses clients, produits et commandes dans PostgreSQL.

## Contenu

| TP | Sujet | Livrables |
|---|---|---|
| TP1 | Découvrir PostgreSQL et administrer une première base | `compose.yaml`, `sql/01` à `sql/03`, compte rendu |
| TP2 | Sécuriser les accès avec les rôles et les permissions | `sql/04_roles_permissions.sql`, compte rendu |
| TP3 | Sauvegarder, restaurer et préparer la reprise | compte rendu (stratégie, commandes, procédure de reprise) |

```
compose.yaml              PostgreSQL 17 + pgAdmin 4 (Docker Compose)
.env.example              Modèle de fichier .env (à copier, sans vrais mots de passe)
sql/
  01_structure.sql        Schéma ventes et 4 tables avec contraintes
  02_donnees.sql          Données fictives
  03_requetes.sql         Requêtes du TP1 (consultation, intégrité, transaction, contrôles)
  04_roles_permissions.sql Rôles RBAC et droits du TP2 (sans mot de passe)
comptes-rendus/           Comptes rendus des TP1, TP2 et TP3 (PDF, avec captures)
```

## Démarrer

```bash
cp .env.example .env        # puis mettre deux mots de passe uniques
docker compose up -d
docker compose ps           # attendre postgres "healthy"
```

pgAdmin : http://localhost:8085 — serveur `postgres`, port `5432`, utilisateur `nova_admin`.

Créer la base `nova_services`, puis exécuter dans l'ordre `sql/01_structure.sql` et `sql/02_donnees.sql` (une seule fois).

## Compétences mises en œuvre

- Déploiement de PostgreSQL et pgAdmin avec Docker Compose (healthcheck, volumes persistants)
- Modélisation : clés primaires et étrangères, contraintes UNIQUE / CHECK / NOT NULL
- Transactions (BEGIN / COMMIT / ROLLBACK)
- Rôles et permissions (RBAC, GRANT / REVOKE, droits par colonne, désactivation de compte)
- Sauvegarde logique `pg_dump`, restauration `pg_restore`, empreinte SHA-256, RPO / RTO, procédure de reprise

> Le fichier `.env`, les mots de passe et les sauvegardes (`backups/`) ne sont jamais publiés.
