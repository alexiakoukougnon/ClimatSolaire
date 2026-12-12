# ClimatSolaire

Application iPhone (SwiftUI) : climat et énergie solaire pour un lieu choisi.

## Prérequis
- Mac avec Xcode, cible iOS 17 minimum.

## Lancer le projet
1. Ouvrir `ClimatSolaire.xcodeproj` dans Xcode.
2. Copier `Secrets.xcconfig.example` en `Secrets.xcconfig` (dans le dossier ClimatSolaire).
3. Remplacer `VOTRE_CLE_ICI` par votre clé FIRMS (https://firms.modaps.eosdis.nasa.gov/api/map_key). Ce fichier est ignoré par Git : la clé n'est jamais publiée.
4. Choisir un iPhone dans le simulateur et lancer (⌘R).

## Fonctionnalités
- 4 onglets : Réchauffement, Solaire, Rentabilité, Feux.
- Lieu partagé entre les onglets (`LieuStore`, `@Observable`, par défaut Orléans).

## APIs utilisées
- NASA POWER (température T2M, ensoleillement), données mensuelles.
- NASA FIRMS (feux satellite), clé requise.

## Hypothèses de calcul
(à compléter : Solaire, Rentabilité)
