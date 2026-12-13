# 
# ClimatSolaire

Application iPhone en SwiftUI. Pour un lieu choisi, elle affiche le réchauffement local depuis 1981, la production d'un toit solaire, sa rentabilité et les feux détectés par satellite.

## Lancer l'application
- Xcode 26, cible iOS 17 minimum, simulateur iPhone.
- Ouvrir `ClimatSolaire.xcodeproj`, choisir un iPhone, puis ⌘R. Une connexion internet est nécessaire.
- Clé FIRMS (obligatoire pour l'onglet Feux) : copier `Secrets.xcconfig.example` en `Secrets.xcconfig`, puis remplacer `VOTRE_CLE_ICI` par sa propre clé NASA FIRMS, gratuite sur https://firms.modaps.eosdis.nasa.gov/api/map_key/. Ce fichier est ignoré par Git, la clé n'est donc jamais publiée.
- Tests : ouvrir `ClimatSolaireTests/ClimatSolaireTests.swift` et cliquer le losange à côté de `CalculsTests`.

## Fonctionnalités
L'application a quatre onglets : Réchauffement, Solaire, Rentabilité et Feux.

**Lieu.** Une loupe permet de chercher un lieu avec `MKLocalSearch` (Apple MapKit). Le lieu par défaut est Orléans. Le lieu choisi est partagé entre les quatre onglets.

**Favoris.** Un menu en trois traits permet d'ajouter le lieu courant, de le retirer ou de revenir à un lieu enregistré. Les favoris sont sauvegardés en JSON dans `UserDefaults` et restent après la fermeture de l'application.

**Réchauffement.** L'écran donne l'écart entre la moyenne 2016-2025 et la moyenne 1981-1990, puis une carte par année. Les données viennent de NASA POWER (température à 2 m, T2M). On utilise les moyennes annuelles (clés « AAAA13 ») et on ignore les valeurs -999, qui signalent une donnée manquante.

**Cache.** Chaque téléchargement réussi est enregistré, une entrée par lieu. Sans réseau, l'application affiche ces données avec le message « Pas de connexion : données enregistrées affichées. ».

**Solaire.** L'écran estime la production annuelle en kWh pour une puissance choisie en kWc, à partir de l'irradiation NASA POWER (ALLSKY_SFC_SW_DWN).

**Rentabilité.** L'écran donne l'investissement, le gain annuel et le nombre d'années pour rentabiliser l'installation.

**Feux.** L'écran montre sur une carte les feux détectés pendant les deux derniers jours dans un carré de 2° autour du lieu. Source : NASA FIRMS (VIIRS SNPP NRT).

Chaque écran gère le chargement, l'erreur et un bouton « Réessayer ».

## APIs utilisées
- NASA POWER, point mensuel : https://power.larc.nasa.gov/docs/services/api/
- NASA FIRMS, zone en CSV : https://firms.modaps.eosdis.nasa.gov/api/area/
- Apple MapKit : `MKLocalSearch` pour la recherche, `Map` pour les cartes.

## Hypothèses de calcul
- Réchauffement = moyenne 2016-2025 moins moyenne 1981-1990.
- Production annuelle (kWh) = irradiation (kWh/m²/jour, moyenne 2015-2025) × 365 × puissance (kWc) × 0,75. Le 0,75 est le rendement global, qui tient compte des pertes de l'onduleur, des câbles et de la chaleur.
- Gain annuel = production autoconsommée × prix de l'électricité, plus surplus × prix de rachat.
- Retour sur investissement (années) = investissement ÷ gain annuel.
- Prix de départ, modifiables dans `Prix.swift` : électricité 0,19 €/kWh (ordre de grandeur du tarif réglementé bleu, CRE), rachat du surplus 0,04 €/kWh (tarif d'achat EDF OA), installation 2 500 €/kWc (ordre de grandeur donné par le sujet), autoconsommation 40 % (hypothèse).

## Organisation du code
- `Models/` : structures décodées depuis le JSON.
- `Services/` : appels réseau et cache.
- `Calculs/` : fonctions pures, testées, et prix.
- `Stores/` : état partagé (`LieuStore`, `FavorisStore`).
- `Views/` : écrans SwiftUI.

## Limites par rapport au sujet
- Pas de géolocalisation au démarrage : le lieu par défaut est Orléans.
- Pas de choix du lieu par appui long sur la carte.
- La recherche utilise `MKLocalSearch` d'Apple, pas Nominatim.
- Pas de graphique du réchauffement, seulement les cartes par année.
- Les prix sont des hypothèses, pas des tarifs en temps réel.
