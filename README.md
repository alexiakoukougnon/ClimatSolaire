# ClimatSolaire
 
Application iPhone en SwiftUI (Swift, MVVM, Swift Charts). Pour un lieu choisi, elle montre le réchauffement depuis 1981, la production d'un toit solaire, la rentabilité d'une installation et les feux détectés par satellite.

Dépôt Git : [https://github.com/alexiakoukougnon/ClimatSolaire](https://github.com/alexiakoukougnon/ClimatSolaire)
 
## Lancer le projet
 
- Développé et testé avec Xcode XX.X (version affichée dans Xcode > About Xcode), iOS 17.6 minimum, simulateur iPhone.
- Ouvrir `ClimatSolaire.xcodeproj`, choisir un simulateur iPhone, puis Run.
- L'onglet Feux a besoin d'une clé NASA FIRMS gratuite :
  1. La demander sur https://firms.modaps.eosdis.nasa.gov/api/map_key/
  2. Dans le dossier `ClimatSolaire/`, copier `Secrets.xcconfig.example` en `Secrets.xcconfig`.
  3. Remplacer `VOTRE_CLE_ICI` par la clé.
 
`Secrets.xcconfig` est ignoré par Git, donc la clé n'est jamais dans le dépôt. Sans clé, les trois autres onglets marchent et l'onglet Feux affiche une erreur.
 
## Ce que fait l'app
 
- **Lieu** : au démarrage, l'app demande la position et se centre dessus. Si l'autorisation est refusée, elle reste sur Orléans. La loupe, présente sur tous les onglets, cherche un autre lieu : les résultats MapKit apparaissent pendant la frappe, avec une pause de 0,3 s pour limiter les requêtes. Quand la barre est vide, un appui long sur la carte (`MapReader`) choisit un point, et son nom est retrouvé par géocodage inverse (`CLGeocoder`).
- **Favoris** : le menu à trois barres enregistre le lieu courant, liste les favoris et permet de les retirer. Ils survivent à un redémarrage (UserDefaults, JSON).
- **Réchauffement** : température moyenne annuelle depuis 1981, écart entre 2016-2025 et 1981-1990, et courbe des températures annuelles (Swift Charts).
- **Solaire** : production annuelle estimée d'un toit, selon la surface ou la puissance en kWc.
- **Rentabilité** : gain annuel et années de retour sur investissement. Le coût par kWc et la part d'autoconsommation se modifient à l'écran.
- **Feux** : détections satellite sur 1 à 5 jours autour du lieu, avec le jour le plus actif et l'intensité maximale.
 
Au lancement, un écran d'accueil animé précède les 4 onglets, qui partagent le même style de cartes colorées (`Views/Style.swift`). Chaque écran gère le chargement, l'erreur (avec un bouton Réessayer) et cite sa source.
 
### Cache
 
Les réponses NASA POWER (température, rayonnement) sont enregistrées dans UserDefaults, par lieu (latitude, longitude). Avant tout appel réseau, l'app regarde le cache : si le lieu y est, aucune requête n'est faite et un message orange s'affiche 2 secondes. Le cache n'expire jamais, ce qui convient à des moyennes climatiques qui bougent peu.
 
## APIs utilisées
 
- NASA POWER, sans clé : température à 2 m (T2M) et rayonnement solaire (ALLSKY_SFC_SW_DWN). https://power.larc.nasa.gov/
- NASA FIRMS, avec clé, pour les feux. La source est VIIRS NOAA-21 en temps quasi réel, et l'API refuse plus de 5 jours par requête. VIIRS SNPP n'est plus alimentée depuis le 2 novembre 2026, d'où ce choix.
- Recherche de lieu : MapKit (`MKLocalSearch`) à la place de Nominatim. Carte avec `MapReader`, position avec CoreLocation, graphique avec Swift Charts.
- Aucune bibliothèque externe, seulement des frameworks d'Apple : SwiftUI, Swift Charts, MapKit, CoreLocation, Observation, Swift Testing.
 
## Hypothèses de calcul
 
- Production annuelle (kWh) = irradiation journalière moyenne × 365 × puissance (kWc) × 0,75. Le 0,75 sert à compter les pertes de l'installation.
- Gain annuel = énergie autoconsommée × prix de l'électricité + surplus × prix de rachat.
- Retour sur investissement (années) = investissement / gain annuel.
- Les prix sont regroupés dans `Calculs/Prix.swift`, où on peut les modifier :
  - électricité : 0,2001 €/kWh TTC (tarif bleu Base 6 kVA, en vigueur depuis le 1er août 2026, délibération CRE 2026-147). Source : (URL de la page consultée), consultée le 14 décembre 2026 ;
  - rachat du surplus : 0,011 €/kWh HT (arrêté du 1er juin 2026, demandes depuis le 5 juin 2026, prime à l'autoconsommation supprimée). Source : (URL), consultée le 14 décembre 2026 ;
  - installation : 2 500 €/kWc, la valeur donnée par le sujet (3 kWc ≈ 7 500 €). À remplacer par un devis ;
  - autoconsommation par défaut : 40 %.
- Ces prix viennent de sites d'information et non des textes officiels. Ce sont des hypothèses datées de décembre 2026.
- Les feux affichés sont des pixels chauds vus par satellite, pas forcément des incendies.
 
## Architecture (MVVM)
 
- `Models/` : structures Codable des réponses d'API.
- `Services/` : un service typé par API (NASA POWER, FIRMS), plus le cache et la localisation. Seuls les services font du réseau.
- `Calculs/` : fonctions pures, sans réseau ni interface (moyennes, écart, production, gain, retour, jour le plus actif). `Prix.swift` y garde les constantes de prix.
- `ViewModels/` : classes `@Observable` (Réchauffement, Solaire, Rentabilité, Feux) qui appellent services et calculs, et exposent chargement, erreur et résultats.
- `Stores/` : état partagé `@Observable`, injecté avec `@Environment` (lieu, favoris).
- `Views/` : écrans SwiftUI qui observent les view models. Pas d'appel réseau ni de calcul dans les vues.
 
## Tests
 
Tests unitaires avec Swift Testing, sans réseau : les calculs, le décodage du JSON NASA POWER (T2M) et la lecture du CSV FIRMS sur de fausses données. Pour les lancer, cliquer le losange d'une structure de tests. Éviter ⌘U, qui lance aussi les tests d'interface.
 
## Limites
 
- La recherche de lieu passe par MapKit et non par Nominatim, ce que le sujet autorise.
- Un seul graphique (températures annuelles). Rien de mensuel pour la production solaire ni la rentabilité.
- Pas d'icône d'application personnalisée.
- Le rayonnement utilisé est horizontal, donc la production est un peu plus prudente que celle de PVGIS.
- Les prix sont des hypothèses, à vérifier avant toute décision réelle.
- Le cache n'expire pas. Pour le vider, supprimer l'app du simulateur.
- Sans clé FIRMS, l'onglet Feux affiche un message d'erreur.
