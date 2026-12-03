# Mordu

> Une application pour consulter les informations nutritionnelles des produits alimentaires (Nutri-Score, calories, macros, ingrédients) grâce à leur code-barres ou à leur nom, garder une liste de ses produits préférés et suivre les calories et les macros consommées chaque jour.

## Auteur

| Nom | Prénom | Compte GitHub |
|-----|--------|---------------|
| POUPLIER | Eliot | eliotpp1 |

## Présentation

**Problème ou besoin :** les informations nutritionnelles sont écrites en petit sur les emballages et difficiles à comparer. L'application les rassemble de façon lisible, avec une explication simple du Nutri-Score.

**Utilisateurs visés :** toute personne qui veut mieux connaître ce qu'elle mange, au supermarché ou chez elle.

**Fonctionnalités principales :**

- Consulter une liste de produits chargée depuis l'API Open Food Facts
- Rechercher des produits par leur nom depuis l'onglet Produits
- Rechercher un produit à partir de son code-barres, en le saisissant ou en le scannant avec la caméra
- Voir le détail d'un produit : image, marque, Nutri-Score expliqué, kcal et macros (protéines, glucides, lipides) pour 100 g, ingrédients
- Liker ou disliker un produit, et retrouver ses produits likés dans un onglet dédié
- Compter ses calories et ses macros de la journée : choisir un produit (par code-barres ou parmi ses produits likés), saisir la quantité en grammes, l'ajouter à sa journée
- Consulter l'historique des calories et des macros consommées, jour par jour
- Retrouver ses likes et son historique après avoir fermé l'application (base de données SQLite sur l'appareil)
- Utiliser l'application dans un navigateur : la version web est déployée automatiquement sur GitHub Pages

## Captures d'écran

| Liste | Recherche | Détail | Likes |
|-------|-----------|--------|-------|
| ![Liste](docs/captures/liste.png) | ![Recherche](docs/captures/recherche.png) | ![Détail](docs/captures/detail.png) | ![Likes](docs/captures/likes.png) |

| Scanner | Calories du jour | Historique |
|---------|------------------|------------|
| ![Scanner](docs/captures/scanner.png) | ![Calories](docs/captures/calories.png) | ![Historique](docs/captures/historique.png) |

## Identité visuelle

![Logo Mordu](docs/logo/final/png/mordu-horizontal.png)

Le logo est le mot « mordu » dont le o porte la trace d'une bouchée ; ce o croqué sert seul d'icône d'app. Couleurs : rouge tomate `#D9402A`, encre `#241A16`, crème `#FFF4E5`.

- Fichiers du logo et règles d'usage : [docs/logo/final/](docs/logo/final/) ([GUIDE.md](docs/logo/final/GUIDE.md)).
- Thème de l'app : `ColorScheme.fromSeed` à partir du rouge tomate (`lib/main.dart`).
- Typographie : **Fredoka** (arrondie) pour les titres, **Nunito Sans** pour le texte. Les fichiers sont embarqués dans `assets/fonts/` (déclarés dans `pubspec.yaml`), donc l'app n'a pas besoin d'internet pour les afficher. Les deux polices sont sous licence SIL OFL ; leurs licences apparaissent dans la page « Licences » de l'app.
- Icônes Android, iOS et web : générées avec `flutter_launcher_icons` depuis `docs/logo/final/app/` (configuration dans `pubspec.yaml`). Pour les régénérer : `dart run flutter_launcher_icons`.

## Écrans

| Écran | Rôle | Fichier |
|-------|------|---------|
| Accueil | Barre de navigation du bas qui permet de passer d'un onglet à l'autre | `lib/screens/home_screen.dart` |
| Produits | Lister les produits chargés depuis l'API et les rechercher par nom ; le titre affiche le nombre de produits | `lib/screens/product_list_screen.dart` |
| Code-barres | Rechercher un produit par son code-barres, saisi ou scanné | `lib/screens/barcode_search_screen.dart` |
| Scanner | Afficher la caméra et renvoyer le premier code-barres lu à l'écran précédent | `lib/screens/scanner_screen.dart` |
| Likes | Lister les produits likés, retirer un like en glissant la carte | `lib/screens/liked_products_screen.dart` |
| Calories | Ajouter un produit (code-barres ou produit liké) et une quantité à sa journée, voir le total du jour en calories et en macros, supprimer une entrée | `lib/screens/daily_consume_screen.dart` |
| Historique | Lister les jours passés avec leur total de calories et de macros ; chaque jour se déplie pour montrer le détail | `lib/screens/history_screen.dart` |
| Détail | Afficher le détail d'un produit, le liker ou le disliker | `lib/screens/detail_screen.dart` |

Le champ de code-barres et ses boutons « Rechercher » et « Scanner » forment un widget réutilisable, `BarcodeInput` (`lib/widgets/barcode_input.dart`). Il est utilisé dans l'onglet Code-barres, qui ouvre le détail du produit trouvé, et dans l'onglet Calories, qui propose de l'ajouter à la journée.

## API utilisée

- **Nom :** Open Food Facts
- **Documentation :** https://openfoodfacts.github.io/openfoodfacts-server/api/ref-v3/
- **Clé nécessaire :** Non. L'API Open Food Facts est publique et gratuite en lecture. Elle demande seulement un en-tête `User-Agent` qui identifie l'application (`Mordu/1.0`).

| Méthode | Endpoint | Utilisé dans |
|---------|----------|--------------|
| GET | `/api/v3/product/{code}?fields=...&lc=fr` | `lib/services/product_service.dart` (`fetchProduct`, `fetchProducts`) |
| GET | `/cgi/search.pl?search_terms=...&json=1&page_size=20&fields=...&lc=fr` | `lib/services/product_service.dart` (`searchProducts`) |

`fetchProduct(code)` récupère un produit par son code-barres. `fetchProducts()` appelle `fetchProduct` en parallèle (`Future.wait`) pour une liste de codes-barres définie dans le service. `searchProducts(query)` recherche les produits dont le nom correspond au texte saisi et renvoie au plus 20 résultats. Le paramètre `fields` limite la réponse aux champs utiles (nom, marque, image, Nutri-Score, nutriments, ingrédients).

## Architecture

```
lib/
├── main.dart
├── models/
│   ├── product.dart
│   └── consumption_entry.dart
├── services/
│   ├── product_service.dart
│   ├── app_database.dart
│   ├── liked_storage.dart
│   └── consumption_storage.dart
├── providers/
│   └── liked_provider.dart
├── screens/
│   ├── home_screen.dart
│   ├── product_list_screen.dart
│   ├── barcode_search_screen.dart
│   ├── scanner_screen.dart
│   ├── liked_products_screen.dart
│   ├── daily_consume_screen.dart
│   ├── history_screen.dart
│   └── detail_screen.dart
└── widgets/
    ├── product_card.dart
    ├── barcode_input.dart
    └── macros_row.dart
```

**Modèles :** `Product` représente un produit Open Food Facts. `ConsumptionEntry` représente un produit consommé : le produit, la quantité en grammes, les calories calculées (`kcal100g × grammes / 100`), les macros calculées de la même façon (`Macros` : protéines, glucides, lipides) et la date. `Product` se construit depuis le JSON de l'API (`fromJson`). `ConsumptionEntry` se convertit en ligne de base de données (`toRow` / `fromRow`) et porte l'`id` de sa ligne, qui sert à la supprimer.

**État global :** un seul `ChangeNotifier`, `LikedModel` (`lib/providers/liked_provider.dart`), fourni à toute l'application dans `main.dart`. Il contient les produits likés, rangés par code-barres, et expose `items`, `count`, `isLiked()`, `add()` et `remove()`.

- **Écran détail** : lit l'état avec `context.watch` pour colorer le bouton 👍, et le modifie avec `context.read` (`add` / `remove`) au clic.
- **Écran Likes** : lit l'état avec `context.watch` pour afficher la liste et le compteur, et le modifie avec `context.read().remove()` quand on glisse une carte.
- **Écran Calories** : lit l'état avec `context.watch` pour activer le bouton « Choisir parmi mes likes », et avec `context.read` pour afficher les produits likés dans une feuille du bas (`showModalBottomSheet`). Le produit choisi est renvoyé avec `Navigator.pop(context, product)`.

Le dislike, lui, reste un état local à l'écran détail (`setState`). Les entrées de consommation sont aussi un état local, celui de l'écran Calories, qui transmet la liste à l'écran Historique par son constructeur.

**Base de données SQLite :** les likes et l'historique sont enregistrés dans une base SQLite, `food_app.db`, avec le package `sqflite`. `AppDatabase` (`lib/services/app_database.dart`) ouvre la base une seule fois et crée les deux tables au premier lancement.

| Table | Colonnes | Utilisée par |
|-------|----------|--------------|
| `liked_products` | `code` (clé primaire), `name`, `brands`, `image_url`, `nutriscore`, `kcal_100g`, `proteins_100g`, `carbs_100g`, `fat_100g`, `ingredients` | `LikedStorage` (`lib/services/liked_storage.dart`) |
| `consumption_entries` | `id` (clé primaire auto-incrémentée), `code`, `name`, `grams`, `calories`, `proteins`, `carbs`, `fat`, `date` | `ConsumptionStorage` (`lib/services/consumption_storage.dart`) |

- **Likes** : `LikedModel` lit la table à sa création (`load`), ajoute une ligne à chaque `add` (`insert`) et la supprime à chaque `remove` (`delete`, par code-barres).
- **Consommation** : l'écran Calories lit la table dans `initState`. Un ajout insère d'abord la ligne, puis affiche l'entrée avec l'`id` renvoyé par la base ; une suppression efface la ligne par son `id`.

La base est en **version 2** : la version 2 a ajouté les colonnes des macros. Une base créée par l'ancienne version est mise à jour au démarrage (`onUpgrade`, avec `ALTER TABLE`), sans perdre les likes ni l'historique ; les anciennes entrées comptent alors 0 g de macros.

**Limite des macros :** Open Food Facts donne les macros pour 100 g des produits emballés, saisies par des bénévoles. Quand une valeur manque, elle compte pour 0 et l'écran Calories l'indique (« Macros non renseignées pour ce produit »).

Si la base ne peut pas être lue, `load()` renvoie une liste vide au lieu de faire planter l'application.

**Sur le web**, `sqflite` ne fonctionne pas directement : l'application utilise `sqflite_common_ffi_web`, une version de SQLite compilée en WebAssembly. Les fichiers `web/sqlite3.wasm` et `web/sqflite_sw.js` qu'elle demande ont été générés avec `dart run sqflite_common_ffi_web:setup` et sont versionnés, pour que le déploiement GitHub Pages fonctionne sans étape en plus.

## Respect des exigences

| N° | Exigence | Où dans le code | Remarque |
|----|----------|-----------------|----------|
| E1 | 4 à 5 écrans minimum | `lib/screens/` : `home_screen`, `product_list_screen`, `barcode_search_screen`, `scanner_screen`, `liked_products_screen`, `daily_consume_screen`, `history_screen`, `detail_screen` | 8 écrans |
| E2 | Liste issue d'un webservice | `product_list_screen.dart`, `FutureBuilder` + `ListView.builder` | Indicateur de chargement (`CircularProgressIndicator`), message « Erreur de chargement » en cas d'échec et « Aucun produit trouvé » si la recherche ne renvoie rien |
| E3 | Écran de détail pour chaque élément | `detail_screen.dart` | Le `Product` sélectionné est passé au constructeur `ProductDetailScreen(product: ...)` |
| E4 | État global avec Provider | `providers/liked_provider.dart`, fourni dans `main.dart` | Liste des produits likés, lue et modifiée depuis l'écran détail et l'écran Likes, lue depuis l'écran Calories |
| E5 | Layouts | `detail_screen.dart`, `product_card.dart`, `liked_products_screen.dart`, `daily_consume_screen.dart`, `history_screen.dart` | Contenu défilant (`ListView`), textes tronqués (`maxLines` + `ellipsis`), images de taille fixe, `SafeArea` pour les boutons du bas |
| E6 | Stateful widget qui modifie le rendu | `detail_screen.dart` (dislike), `home_screen.dart` (onglet actif), `daily_consume_screen.dart` (calories), `barcode_input.dart` (recherche) | Le bouton 👎 se remplit et devient rouge ; l'onglet sélectionné change l'écran affiché ; les calories se recalculent pendant la saisie de la quantité et le total du jour se met à jour ; le champ code-barres affiche un chargement puis une erreur si le produit est introuvable |
| E7 | Navigation | `widgets/product_card.dart` (`Navigator.push`), `home_screen.dart` (`NavigationBar`), `barcode_input.dart` / `scanner_screen.dart`, `daily_consume_screen.dart` | Le produit cliqué est transmis à l'écran détail, depuis la liste, la recherche ou les likes ; le scanner renvoie le code lu avec `Navigator.pop(context, code)` ; l'écran Calories passe ses entrées à l'écran Historique |

## Installation et lancement

Prérequis : Flutter 3.50.1.

```bash
git clone https://github.com/eliotpp1/2627-ESGI-M2-IW-Flutter.git
cd 2627-ESGI-M2-IW-Flutter
flutter pub get
flutter run
```

**Scanner :** le scan utilise la caméra (package `mobile_scanner`), il faut donc lancer l'application sur un vrai téléphone. Sur iOS, la permission caméra est demandée au premier scan (`NSCameraUsageDescription` dans `ios/Runner/Info.plist`). Sur un simulateur, on peut toujours saisir le code-barres à la main.

### Version web

Le workflow `.github/workflows/deploy.yml` construit la version web (`flutter build web --release`) et la publie sur GitHub Pages à chaque push sur `main` ; on peut aussi le lancer à la main depuis l'onglet Actions. Pour l'activer : **Settings > Pages > Source = « GitHub Actions »**.

L'application est alors disponible sur `https://<compte>.github.io/<nom-du-dépôt>/`.


## Difficultés rencontrées

- **Hot reload et état :** après l'ajout d'une variable dans un `State` ou d'un Provider dans `main.dart`, le hot reload provoquait des erreurs (`Null is not a subtype of TextEditingController`, `ProviderNotFoundException`). Solution : faire un hot restart, car le hot reload ne relance ni `main()` ni l'initialisation des `State` existants.

## Pistes d'amélioration
