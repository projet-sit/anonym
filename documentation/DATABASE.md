# ANONYM — Schéma de Base de Données

## 1. Tables

### users
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| email | VARCHAR(255) | NOT NULL, UNIQUE | Adresse email |
| password_hash | VARCHAR(255) | NOT NULL | Mot de passe haché (BCrypt) |
| username | VARCHAR(50) | NOT NULL, UNIQUE | Nom d'utilisateur |
| account_status | VARCHAR(20) | DEFAULT 'ACTIVE' | ACTIVE, SUSPENDED, DELETED |
| email_verified | BOOLEAN | DEFAULT FALSE | Vérification email |
| phone_verified | BOOLEAN | DEFAULT FALSE | Vérification téléphone |
| created_at | TIMESTAMP | DEFAULT NOW() | Date de création |
| updated_at | TIMESTAMP | DEFAULT NOW() | Date de modification |
| deleted_at | TIMESTAMP | NULLABLE | Soft delete |

### user_profiles
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| user_id | UUID | FK→users, UNIQUE | Référence utilisateur |
| display_name | VARCHAR(100) | NULLABLE | Nom d'affichage |
| avatar_url | VARCHAR(500) | NULLABLE | URL de l'avatar |
| biography | TEXT | NULLABLE | Biographie |
| created_at | TIMESTAMP | DEFAULT NOW() | Date de création |
| updated_at | TIMESTAMP | DEFAULT NOW() | Date de modification |

### anonymous_links
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| user_id | UUID | FK→users | Référence utilisateur |
| public_token | VARCHAR(100) | NOT NULL, UNIQUE | Token public du lien |
| is_active | BOOLEAN | DEFAULT TRUE | Lien activé/désactivé |
| max_messages_per_day | INTEGER | DEFAULT 100 | Limite de messages/jour |
| created_at | TIMESTAMP | DEFAULT NOW() | Date de création |
| updated_at | TIMESTAMP | DEFAULT NOW() | Date de modification |
| deactivated_at | TIMESTAMP | NULLABLE | Date de désactivation |

### messages
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| anonymous_link_id | UUID | FK→anonymous_links | Référence lien |
| content | TEXT | NOT NULL | Contenu du message |
| sender_signature | VARCHAR(100) | NULLABLE | Signature optionnelle (volontaire) |
| sender_ip_hash | VARCHAR(64) | NULLABLE | IP hashée (sécurité uniquement) |
| is_read | BOOLEAN | DEFAULT FALSE | Statut de lecture |
| is_reported | BOOLEAN | DEFAULT FALSE | Signalé |
| created_at | TIMESTAMP | DEFAULT NOW() | Date d'envoi |
| read_at | TIMESTAMP | NULLABLE | Date de lecture |
| deleted_at | TIMESTAMP | NULLABLE | Soft delete |

### message_reports
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| message_id | UUID | FK→messages | Référence message |
| reporter_id | UUID | FK→users (nullable) | Référence rapporteur |
| reason | VARCHAR(255) | NOT NULL | Motif du signalement |
| status | VARCHAR(20) | DEFAULT 'PENDING' | PENDING, REVIEWED, RESOLVED, DISMISSED |
| created_at | TIMESTAMP | DEFAULT NOW() | Date du signalement |
| reviewed_at | TIMESTAMP | NULLABLE | Date de révision |
| reviewed_by | UUID | FK→users (nullable) | Modérateur |

### notifications
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| user_id | UUID | FK→users | Référence utilisateur |
| title | VARCHAR(255) | NOT NULL | Titre de la notification |
| body | TEXT | NULLABLE | Corps de la notification |
| is_read | BOOLEAN | DEFAULT FALSE | Statut de lecture |
| type | VARCHAR(50) | DEFAULT 'MESSAGE' | Type de notification |
| data | JSONB | DEFAULT '{}' | Données additionnelles |
| created_at | TIMESTAMP | DEFAULT NOW() | Date de création |
| read_at | TIMESTAMP | NULLABLE | Date de lecture |

### user_settings
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| user_id | UUID | FK→users, UNIQUE | Référence utilisateur |
| theme | VARCHAR(20) | DEFAULT 'system' | Thème (light/dark/system) |
| notification_preferences | JSONB | DEFAULT '{}' | Préférences notifications |
| privacy_preferences | JSONB | DEFAULT '{}' | Préférences confidentialité |
| created_at | TIMESTAMP | DEFAULT NOW() | Date de création |
| updated_at | TIMESTAMP | DEFAULT NOW() | Date de modification |

### shared_posts
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| user_id | UUID | FK→users | Référence utilisateur |
| message_id | UUID | FK→messages | Référence message |
| template_id | VARCHAR(50) | DEFAULT 'minimalist' | Modèle utilisé |
| response_text | TEXT | NULLABLE | Réponse personnelle |
| image_url | VARCHAR(500) | NULLABLE | URL de l'image générée |
| format | VARCHAR(20) | DEFAULT 'square' | square ou story |
| created_at | TIMESTAMP | DEFAULT NOW() | Date de création |

### payment_transactions
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| user_id | UUID | FK→users | Référence utilisateur |
| amount | DECIMAL(12,2) | NOT NULL | Montant |
| currency | VARCHAR(3) | DEFAULT 'XOF' | Devise |
| provider | VARCHAR(50) | NOT NULL | Fournisseur (MTN, Moov) |
| transaction_reference | VARCHAR(255) | NOT NULL, UNIQUE | Référence transaction |
| status | VARCHAR(20) | DEFAULT 'PENDING' | PENDING, COMPLETED, FAILED, CANCELLED |
| created_at | TIMESTAMP | DEFAULT NOW() | Date de création |
| verified_at | TIMESTAMP | NULLABLE | Date de vérification |

### subscriptions
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| user_id | UUID | FK→users, UNIQUE | Référence utilisateur |
| plan | VARCHAR(20) | DEFAULT 'free' | free ou premium |
| status | VARCHAR(20) | DEFAULT 'active' | active, expired, cancelled |
| started_at | TIMESTAMP | DEFAULT NOW() | Date de début |
| expires_at | TIMESTAMP | NULLABLE | Date d'expiration |
| auto_renew | BOOLEAN | DEFAULT FALSE | Renouvellement automatique |

### user_sessions
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| user_id | UUID | FK→users | Référence utilisateur |
| refresh_token_hash | VARCHAR(255) | NOT NULL, UNIQUE | Hash du refresh token |
| device_info | VARCHAR(255) | NULLABLE | Informations appareil |
| expires_at | TIMESTAMP | NOT NULL | Date d'expiration |
| created_at | TIMESTAMP | DEFAULT NOW() | Date de création |
| revoked_at | TIMESTAMP | NULLABLE | Date de révocation |

### rate_limits
| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PK, gen_random_uuid() | Identifiant unique |
| identifier | VARCHAR(255) | NOT NULL | Identifiant (IP, token) |
| endpoint | VARCHAR(255) | NOT NULL | Endpoint ciblé |
| request_count | INTEGER | DEFAULT 0 | Nombre de requêtes |
| window_start | TIMESTAMP | DEFAULT NOW() | Début de la fenêtre |
| blocked_until | TIMESTAMP | NULLABLE | Blocage jusqu'à |

## 2. Index

Index créés sur toutes les clés étrangères et colonnes fréquemment interrogées pour optimiser les performances.

## 3. Migrations Flyway

- `V1__initial_schema.sql` — Schéma initial complet

Pour ajouter une migration : créer `V2__description.sql` dans `src/main/resources/db/migration/`

## 4. Règles de Sécurité des Données

- Aucun champ d'identification des expéditeurs anonymes (nom, email, téléphone, IP non hashée) dans les tables accessibles
- `sender_ip_hash` est hashé (SHA-256) et accessible uniquement aux administrateurs
- Soft delete sur `messages` et `users` pour conserver l'historique de modération
