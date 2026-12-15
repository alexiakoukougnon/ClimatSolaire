# ClimatSolaire

Application iPhone en SwiftUI qui montre, pour un lieu choisi, le réchauffement depuis 1981, la production d'un toit solaire, la rentabilité d'une installation et les feux détectés par satellite.

## Lancer le projet

- Xcode 26 (à confirmer dans Xcode → About Xcode), cible iOS 17 minimum.
- Ouvrir `ClimatSolaire.xcodeproj`, choisir un simulateur iPhone, puis Run.
- Clé NASA FIRMS (obligatoire pour l'onglet Feux) :
  1. Demander une clé gratuite sur https://firms.modaps.eosdis.nasa.gov/api/map_key/
  2. Copier `Secrets.xcconfig.example` en `Secrets.xcconfig`.
  3. Remplacer `VOTRE_CLE_ICI` par la clé.
- `Secrets.xcconfig` est ignoré par Git : la clé n'est jamais dans le dépôt. Sans clé, les trois autres onglets fonctionnent, l'onglet Feux affiche une erreur.

## Fonctionnalités

- **Démarrage** : un écran d'accueil avec un soleil animé s'affiche 1,5 seconde pendant que l'app se prépare.
- **Lieu** : au démarrage, l'app demande la position de l'utilisateur et se centre dessus. Si l'autorisation est refusée, elle reste sur Orléans. La loupe, accessible depuis tous les onglets, ouvre la recherche : les résultats s'affichent pendant la saisie. Quand la barre est vide, un appui long sur la carte choisit directement un point (le nom du lieu est retrouvé par géocodage inverse).
- **Favoris** : le menu à trois barres enregistre le lieu courant, liste les favoris et permet d'en retirer. Ils sont conservés entre deux lancements (UserDefaults, JSON).
- **Réchauffement** : température moyenne annuelle depuis 1981, écart entre 2016-2025 et 1981-1990 en grande carte, courbe Swift Charts de la moyenne par an, et une carte par année colorée du bleu (froid) au rouge (chaud). Les données sont mises en cache : si le réseau est coupé, le dernier résultat est affiché avec un message.
- **Solaire** : production annuelle estimée d'un toit selon la puissance en kWc.
- **Rentabilité** : gain annuel et années de retour sur investissement. Le coût par kWc et la part d'autoconsommation sont modifiables.
- **Feux** : détections satellite sur 1 à 5 jours autour du lieu, jour le plus actif et intensité maximale, sur une carte.

Chaque écran gère le chargement, l'erreur avec bouton Réessayer, et cite sa source.

## APIs utilisées

- NASA POWER (température à 2 m, T2M, et rayonnement solaire ALLSKY_SFC_SW_DWN), sans clé : https://power.larc.nasa.gov/
- NASA FIRMS (feux), avec clé. Source VIIRS NOAA-21 en temps quasi réel : l'API refuse plus de 5 jours par requête. La source VIIRS SNPP n'est plus alimentée depuis le 2 novembre 2026.
- Recherche de lieu : MapKit (`MKLocalSearch`) à la place de Nominatim. Géocodage inverse pour l'appui long : `CLGeocoder`.

## Hypothèses de calcul

- Production annuelle (kWh) = irradiation journalière moyenne × 365 × puissance (kWc) × 0,75. Le coefficient 0,75 représente les pertes de l'installation.
- Gain annuel = énergie autoconsommée × prix de l'électricité + surplus × prix de rachat.
- Retour sur investissement (années) = investissement / gain annuel.
- Prix, modifiables dans `Prix.swift` :
  - électricité : 0,2001 €/kWh TTC (tarif bleu Base 6 kVA, en vigueur depuis le 1er août 2026, délibération CRE 2026-147) ;
  - rachat du surplus : 0,011 €/kWh HT (arrêté du 1er juin 2026, demandes depuis le 5 juin 2026, prime à l'autoconsommation supprimée) ;
  - installation : 2 500 €/kWc ;
  - autoconsommation par défaut : 40 %.
- Ces prix viennent de sites d'information (Selectra, JeChange), pas des textes officiels : ce sont des hypothèses datées de décembre 2026.
- Les feux affichés sont des pixels chauds vus par satellite, pas forcément des incendies.

## Organisation du code

- `Models/` : structures Codable des réponses d'API.
- `Services/` : appels réseau (NASA POWER, FIRMS, cache, localisation).
- `Calculs/` : fonctions pures (moyennes, écart, production, gain, retour).
- `Stores/` : état partagé en `@Observable` (lieu, favoris).
- `ViewModels/` : un view model `@Observable` par écran (Réchauffement, Solaire, Rentabilité, Feux). Il charge les données et prépare les valeurs affichées ; la vue ne fait aucun appel réseau.
- `Views/` : écrans SwiftUI, écran de démarrage (`SplashView`), choix du lieu sur carte (`CarteChoixView`) et style commun des cartes (`Style.swift`).
- Tests unitaires (Swift Testing), sans réseau : calculs et décodage JSON de NASA POWER et du CSV FIRMS avec de fausses données. Lancer en cliquant le losange d'une structure de tests (éviter ⌘U, qui lance aussi les tests d'interface).

## Limites

- Recherche de lieu avec MapKit et non Nominatim.
- Le rayonnement utilisé est horizontal, ce qui donne une production un peu plus prudente que PVGIS.
- Les prix sont des hypothèses, à vérifier avant toute décision réelle.
- Pas d'icône d'application personnalisée.
