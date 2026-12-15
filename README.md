# ClimatSolaire
 
Application iPhone en SwiftUI (framework : SwiftUI, langage Swift, architecture MVVM, graphiques avec Swift Charts) qui montre, pour un lieu choisi, le réchauffement depuis 1981, la production d'un toit solaire, la rentabilité d'une installation et les feux détectés par satellite.
 
## Lancer le projet
 
- Développé et testé avec Xcode 26, iOS 17.6 minimum, simulateur iPhone.
- Ouvrir `ClimatSolaire.xcodeproj`, choisir un simulateur iPhone, puis Run.
- Clé NASA FIRMS (obligatoire pour l'onglet Feux) :
  1. Demander une clé gratuite sur https://firms.modaps.eosdis.nasa.gov/api/map_key/
  2. Dans le dossier `ClimatSolaire/`, copier `Secrets.xcconfig.example` en `Secrets.xcconfig`.
  3. Remplacer `VOTRE_CLE_ICI` par la clé.
- `Secrets.xcconfig` est ignoré par Git : la clé n'est jamais dans le dépôt. Sans clé, les trois autres onglets fonctionnent, l'onglet Feux affiche une erreur.
 
## Fonctionnalités
 
- **Lieu** : au démarrage, l'app demande la position de l'utilisateur et se centre dessus. Si l'autorisation est refusée, elle reste sur Orléans. La loupe permet de chercher un autre lieu, accessible depuis tous les onglets : les résultats MapKit s'affichent pendant la frappe (après une courte pause de 0,3 s pour limiter les requêtes). Quand la barre est vide, un appui long sur la carte (`MapReader`) choisit directement un point, dont le nom est retrouvé par géocodage inverse (`CLGeocoder`).
- **Favoris** : le menu à trois barres enregistre le lieu courant, liste les favoris et permet d'en retirer. Ils sont conservés entre deux lancements (UserDefaults, JSON).
- **Réchauffement** : température moyenne annuelle depuis 1981, écart entre 2016-2025 et 1981-1990, et graphique en courbe (Swift Charts) des températures annuelles.
- **Solaire** : production annuelle estimée d'un toit selon la surface ou la puissance en kWc.
- **Rentabilité** : gain annuel et années de retour sur investissement. Le coût par kWc et la part d'autoconsommation sont modifiables.
- **Feux** : détections satellite sur 1 à 5 jours autour du lieu, jour le plus actif et intensité maximale.
- **Démarrage** : écran d'accueil animé, puis les 4 onglets avec des cartes colorées (style commun dans `Views/Style.swift`).
- **Cache** : les réponses NASA POWER (température, rayonnement) sont enregistrées dans UserDefaults, par lieu (latitude, longitude). Avant tout appel réseau, l'app regarde le cache : si le lieu y est, aucune requête n'est faite et un message orange s'affiche 2 secondes. Le cache n'a pas de date d'expiration : ce sont des moyennes climatiques qui changent peu.
 
Chaque écran gère le chargement, l'erreur avec bouton Réessayer, et cite sa source.
 
## APIs utilisées
 
- NASA POWER (température à 2 m, T2M, et rayonnement solaire ALLSKY_SFC_SW_DWN), sans clé : https://power.larc.nasa.gov/
- NASA FIRMS (feux), avec clé. Source VIIRS NOAA-21 en temps quasi réel : l'API refuse plus de 5 jours par requête. La source VIIRS SNPP n'est plus alimentée depuis le 2 novembre 2026.
- Recherche de lieu : MapKit (`MKLocalSearch`) à la place de Nominatim ; carte avec `MapReader` ; position : CoreLocation ; graphique : Swift Charts.
- Aucune bibliothèque externe : uniquement les frameworks d'Apple (SwiftUI, Swift Charts, MapKit, CoreLocation, Observation, Swift Testing).
 
## Hypothèses de calcul
 
- Production annuelle (kWh) = irradiation journalière moyenne × 365 × puissance (kWc) × 0,75. Le coefficient 0,75 représente les pertes de l'installation.
- Gain annuel = énergie autoconsommée × prix de l'électricité + surplus × prix de rachat.
- Retour sur investissement (années) = investissement / gain annuel.
- Prix, regroupés et modifiables dans `Calculs/Prix.swift` :
  - électricité : 0,2001 €/kWh TTC (tarif bleu Base 6 kVA, en vigueur depuis le 1er août 2026, délibération CRE 2026-147). Source : https://selectra.info/energie/actualites/marche/nouveaux-prix-electricite-tarif-bleu-1er-aout-2026 (voir aussi https://www.edf.fr/collectivites/decryptages/normes-et-reglementations/trv-aout-2026), consultée le 14 décembre 2026 ;
  - rachat du surplus : 0,011 €/kWh HT (arrêté du 1er juin 2026, demandes depuis le 5 juin 2026, prime à l'autoconsommation supprimée). Source : https://climate.selectra.com/fr/panneaux-solaires/edf-oa-solaire, consultée le 14 décembre 2026 ;
  - installation : 2 500 €/kWc, valeur de référence donnée par le sujet (3 kWc ≈ 7 500 €), à remplacer par un devis ;
  - autoconsommation par défaut : 40 %.
- Ces prix viennent de sites d'information, pas des textes officiels : ce sont des hypothèses datées de décembre 2026.
- Les feux affichés sont des pixels chauds vus par satellite, pas forcément des incendies.
 
## Architecture (MVVM)
 
- `Models/` : structures Codable des réponses d'API.
- `Services/` : un service typé par API (NASA POWER, FIRMS), le cache et la localisation. Seuls les services font du réseau.
- `Calculs/` : fonctions pures sans réseau ni interface (moyennes, écart, production, gain, retour, jour le plus actif), et `Prix.swift` pour les constantes de prix.
- `ViewModels/` : classes `@Observable` (Réchauffement, Solaire, Rentabilité, Feux) qui appellent services et calculs et exposent chargement, erreur et résultats.
- `Stores/` : état partagé `@Observable` injecté avec `@Environment` (lieu, favoris).
- `Views/` : écrans SwiftUI qui observent les view models ; aucun appel réseau ni calcul dans les vues.
 
## Tests
 
Tests unitaires (Swift Testing), sans réseau : calculs, décodage JSON NASA POWER (T2M) et lecture du CSV FIRMS avec de fausses données. Lancer en cliquant le losange d'une structure de tests (éviter ⌘U, qui lance aussi les tests d'interface).
 
## Limites
 
- Recherche de lieu avec MapKit et non Nominatim (autorisé par le sujet, à justifier à l'oral).
- Un seul graphique (températures annuelles) : pas de graphique mensuel de la production solaire ni de la rentabilité.
- Pas d'icône d'application personnalisée.
- Le rayonnement utilisé est horizontal, ce qui donne une production un peu plus prudente que PVGIS.
- Les prix sont des hypothèses, à vérifier avant toute décision réelle.
- Cache sans expiration (pour le vider, supprimer l'app du simulateur).
- Sans clé FIRMS, l'onglet Feux affiche un message d'erreur.
 

 
