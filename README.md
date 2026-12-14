# ClimatSolaire

Application iPhone en SwiftUI. Pour un lieu choisi, elle affiche le réchauffement local depuis 1981, la production d'un toit solaire, sa rentabilité et les feux détectés par satellite.

## Lancer l'application
- Xcode 26, cible iOS 17 minimum, simulateur iPhone.
- Ouvrir `ClimatSolaire.xcodeproj`, choisir un iPhone, puis ⌘R. Une connexion internet est nécessaire.
- Clé FIRMS (obligatoire pour l'onglet Feux) : copier `Secrets.xcconfig.example` en `Secrets.xcconfig`, puis remplacer `VOTRE_CLE_ICI` par sa propre clé NASA FIRMS, gratuite sur https://firms.modaps.eosdis.nasa.gov/api/map_key/. Ce fichier est ignoré par Git : la clé n'est jamais publiée.
- Tests : ouvrir `ClimatSolaireTests/` et cliquer le losange à côté d'un groupe de tests (`CalculsTests`, `SolaireServiceTests`).

## Fonctionnalités
L'application a quatre onglets : Réchauffement, Solaire, Rentabilité et Feux.

**Lieu.** Une loupe (en haut à droite de chaque onglet) permet de chercher un lieu avec `MKLocalSearch` (Apple MapKit). Le lieu par défaut est Orléans. Le lieu choisi est partagé entre les quatre onglets.

**Favoris.** Un menu en trois traits permet d'ajouter le lieu courant, de le retirer ou de revenir à un lieu enregistré. Les favoris sont sauvegardés en JSON dans `UserDefaults` et restent après la fermeture de l'application.

**Réchauffement.** L'écran donne l'écart entre la moyenne 2016-2025 et la moyenne 1981-1990, puis une carte par année, colorée du bleu (année fraîche) au rouge (année chaude). Les données viennent de NASA POWER (température à 2 m, T2M). On utilise les moyennes annuelles (clés « AAAA13 ») et on ignore les valeurs -999, qui signalent une donnée manquante.

**Cache.** Chaque téléchargement réussi est enregistré, une entrée par lieu. Sans réseau, l'application affiche ces données avec le message « Pas de connexion : données enregistrées affichées. ».

**Solaire.** L'écran estime la production annuelle en kWh pour une puissance choisie en kWc, à partir de l'irradiation NASA POWER (ALLSKY_SFC_SW_DWN).

**Rentabilité.** L'écran donne l'investissement, le gain annuel et le nombre d'années pour rentabiliser l'installation. L'utilisateur peut modifier la puissance, le coût par kWc (par exemple avec son devis) et le taux d'autoconsommation.

**Feux.** L'utilisateur choisit une période de 1 à 5 jours (limite de l'API FIRMS par requête). L'écran affiche le nombre de détections dans un carré de 2° autour du lieu, le jour le plus actif, la détection la plus intense et leur position sur une carte (limitée à 300 points). Source : NASA FIRMS, capteur VIIRS NOAA-21 (NRT). Une détection est un pixel chaud, pas forcément un incendie.

Chaque écran gère le chargement, l'erreur et un bouton « Réessayer », et cite ses sources.

## APIs utilisées
- NASA POWER, point mensuel : https://power.larc.nasa.gov/docs/services/api/
- NASA FIRMS, zone en CSV : https://firms.modaps.eosdis.nasa.gov/api/area/
- Apple MapKit : `MKLocalSearch` pour la recherche, `Map` pour les cartes.

## Hypothèses de calcul
- Réchauffement = moyenne 2016-2025 moins moyenne 1981-1990.
- Production annuelle (kWh) = irradiation (kWh/m²/jour, moyenne 2015-2025) × 365 × puissance (kWc) × 0,75. Le 0,75 est le rendement global, qui tient compte des pertes de l'onduleur, des câbles et de la chaleur.
- Gain annuel = production autoconsommée × prix de l'électricité, plus surplus × prix de rachat.
- Retour sur investissement (années) = investissement ÷ gain annuel.
- Prix de départ (décembre 2026), regroupés dans `Prix.swift` et modifiables dans l'application : électricité 0,19 €/kWh (tarif réglementé bleu, CRE), rachat du surplus 0,04 €/kWh (tarif d'achat EDF OA), installation 2 500 €/kWc (valeur de référence donnée par le sujet), autoconsommation 40 % (hypothèse).
- Capteur FIRMS : d'après l'API `data_availability`, `VIIRS_SNPP_NRT` n'a plus de données après le 2 novembre 2026, donc l'application utilise `VIIRS_NOAA21_NRT` (disponible jusqu'au 13 décembre 2026).

## Organisation du code
- `Models/` : structures décodées depuis le JSON.
- `Services/` : appels réseau, lecture du CSV et cache.
- `Calculs/` : fonctions pures, testées, et prix.
- `Stores/` : état partagé (`LieuStore`, `FavorisStore`).
- `Views/` : écrans SwiftUI.

## Limites par rapport au sujet
- Pas de géolocalisation au démarrage : le lieu par défaut est Orléans.
- Pas de choix du lieu par appui long sur la carte (la recherche par texte est fournie).
- La recherche utilise `MKLocalSearch` d'Apple, pas Nominatim.
- Pas de graphique du réchauffement ni du gain cumulé : le réchauffement est présenté en cartes.
- L'estimation solaire utilise l'irradiation sur surface horizontale : elle est plus prudente que PVGIS.
- Les prix sont des hypothèses datées, pas des tarifs en temps réel.
- Les appels réseau sont encore faits depuis les vues, sans view model (voir la liste des améliorations prévues).
