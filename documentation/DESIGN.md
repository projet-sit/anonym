# ANONYM — Design System et Identité Visuelle

## 1. Direction Artistique

- Minimalisme moderne
- Interface épurée
- Typographie contemporaine (Inter via Google Fonts)
- Cartes élégantes avec coins arrondis
- Espacements harmonieux
- Icônes cohérentes (Material Icons)
- Animations discrètes (flutter_animate)
- Transitions fluides
- Micro-interactions
- Mode clair et mode sombre

## 2. Palette de Couleurs

| Rôle | Clair | Sombre | Usage |
|------|-------|--------|-------|
| Primaire | #6B21A8 | #8B5CF6 | Boutons principaux, éléments actifs |
| Secondaire | #A855F7 | #C084FC | Boutons secondaires, accents |
| Fond | #F8FAFC | #0F172A | Arrière-plan des écrans |
| Surface | #FFFFFF | #1E293B | Cartes, composants |
| Texte primaire | #0F172A | #F8FAFC | Titres, texte principal |
| Texte secondaire | #64748B | #94A3B8 | Sous-titres, texte d'aide |
| Succès | #10B981 | #10B981 | Confirmations, validations |
| Erreur | #EF4444 | #EF4444 | Erreurs, suppressions |

## 3. Typographie

- **Police principale** : Inter (Google Fonts)
- **Poids** : 400 (régulier), 500 (medium), 600 (semi-bold), 700 (bold)
- **Titres** : 24-32px, semi-bold ou bold
- **Corps** : 14-16px, régulier
- **Texte secondaire** : 12-14px, régulier, gris neutre

## 4. Composants Réutilisables

### AnonymButton
Variantes : primary, secondary, outline, ghost
- Hauteur : 56px
- Rayon : 12px
- Police : 16px, bold

### AnonymCard
- Fond : blanc (clair) / #1E293B (sombre)
- Rayon : 16px
- Ombre : légère (2px) ou moyenne (4px)

### AnonymTextField
- Fond rempli
- Rayon : 12px
- Bordure : #E2E8F0 (clair) / #334155 (sombre)
- Focus : bordure violet primaire (2px)

### MessageBubble
- Carte avec point de statut (lu/non lu)
- Actions : partager, signaler, supprimer

## 5. Écrans

1. **Splash** — Logo ANONYM, chargement
2. **Connexion / Inscription** — Formulaire avec validation
3. **Mot de passe oublié / Réinitialisation** — Flux de récupération
4. **Accueil** — Bienvenue, compteurs, lien personnel, activité récente
5. **Messages** — Liste avec filtres (tous/non lus/lus), pagination
6. **Partager** — Éditeur de publication, modèles graphiques, historique
7. **Profil** — Photo, nom, username, lien, paramètres, premium

## 6. Navigation

Barre de navigation inférieure avec 4 onglets :
1. Accueil
2. Messages
3. Partager
4. Profil

## 7. Assets

- `assets/images/` — Images de l'application
- `assets/icons/` — Icônes personnalisées
- `assets/templates/` — Modèles de publication
- `assets/fonts/` — Polices Inter
