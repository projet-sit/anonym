# ANONYM — Politique de Sécurité et d'Anonymat

## 1. Principes Fondamentaux

- **Anonymat réel** : l'identité de l'expéditeur n'est jamais révélée au destinataire (sauf identification volontaire explicite)
- **Aucune donnée d'identification des expéditeurs anonymes** n'est stockée dans les tables accessibles aux utilisateurs
- **Données techniques minimales** : seule l'adresse IP hashée (SHA-256) est conservée temporairement à des fins de sécurité
- **Durée de conservation définie** : les données techniques sont conservées pour la modération et la lutte contre le spam, puis supprimées

## 2. Authentification

- Mots de passe hachés avec **BCrypt** (jamais en clair)
- **JWT** avec :
  - Access token de courte durée (15 minutes)
  - Refresh token avec rotation (7 jours)
  - Révocation des sessions en cas de vol détecté
- Stockage sécurisé des tokens sur le téléphone (iOS Keychain / Android EncryptedSharedPreferences)
- Protection contre la réutilisation des refresh tokens révoqués

## 3. Protection des Données

- Aucune donnée d'identification des expéditeurs anonymes (nom, email, téléphone, IP, localisation) n'est exposée au destinataire
- Identification volontaire : l'expéditeur peut choisir de signer son message, et est clairement informé de ce qui sera communiqué
- Les notifications push ne contiennent jamais le contenu sensible d'un message sans autorisation explicite

## 4. Modération et Protection des Utilisateurs

- Limitation du nombre de messages par lien et par jour
- Détection des envois automatisés (rate limiting)
- Signalement des messages par les destinataires
- Filtrage des contenus interdits (menaces, harcèlement, données personnelles, contenus dangereux)
- Suspension temporaire de réception et désactivation du lien personnel
- Espace administrateur avec rôles et permissions stricts

## 5. Paiements

- Aucune information de paiement confidentielle stockée
- Vérification des transactions côté backend
- Architecture compatible avec MTN Mobile Money et Moov Money (Bénin)
- Paiement désactivé jusqu'à configuration d'un prestataire réel

## 6. Conformité

- Respect des principes de minimisation des données
- Droit à l'oubli : suppression du compte et des données associées
- Routes publiques distinctes des routes privées
- Logs structurés sans données sensibles
