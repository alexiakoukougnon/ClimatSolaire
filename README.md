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
### Réchauffement (onglet 1)
- Source : NASA POWER, température à 2 m (T2M), données mensuelles de 1981 à 2025 (dernière année complète).
- Les moyennes annuelles sont les valeurs dont la clé se termine par « 13 » (ex. 198113). Les valeurs -999 (donnée manquante) sont ignorées.
- Résultat affiché : écart entre la moyenne 2016-2025 et la moyenne 1981-1990, puis une carte par année.
- Chargement, erreur et bouton « Réessayer » gérés.

### Cache
- Après chaque téléchargement réussi, les données sont sauvegardées (UserDefaults, une entrée par lieu).
- Sans réseau, les données sauvegardées sont affichées avec le message « Pas de connexion : données enregistrées affichées. ».

## APIs utilisées
- NASA POWER (température T2M, ensoleillement), données mensuelles.
- NASA FIRMS (feux satellite), clé requise.

## Hypothèses de calcul
(à compléter : Solaire, Rentabilité)
