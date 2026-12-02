# Food App

> Une application pour consulter les informations nutritionnelles des produits alimentaires (Nutri-Score, calories, ingrédients) grâce à leur code-barres, et garder une liste de ses produits préférés.

## Auteur

| Nom | Prénom | Compte GitHub |
|-----|--------|---------------|
| POUPLIER | Eliot | eliotpp1 |

## Présentation

**Problème ou besoin :** les informations nutritionnelles sont écrites en petit sur les emballages et difficiles à comparer. L'application les rassemble de façon lisible, avec une explication simple du Nutri-Score.

**Utilisateurs visés :** toute personne qui veut mieux connaître ce qu'elle mange, au supermarché ou chez elle.

**Fonctionnalités principales :**

- Consulter une liste de produits chargée depuis l'API Open Food Facts
- Rechercher un produit à partir de son code-barres
- Voir le détail d'un produit : image, marque, Nutri-Score expliqué, kcal pour 100 g, ingrédients
- Liker ou disliker un produit, et retrouver ses produits likés dans un onglet dédié

## Captures d'écran

| Liste | Recherche | Détail | Likes |
|-------|-----------|--------|-------|
| ![Liste](docs/captures/liste.png) | ![Recherche](docs/captures/recherche.png) | ![Détail](docs/captures/detail.png) | ![Likes](docs/captures/likes.png) |

## Écrans

| Écran | Rôle | Fichier |
|-------|------|---------|
| Accueil | Barre de navigation du bas qui permet de passer d'un onglet à l'autre | `lib/screens/home_screen.dart` |
| Produits | Lister les produits chargés depuis l'API | `lib/screens/product_list_screen.dart` |
| Code-barres | Rechercher un produit par son code-barres | `lib/screens/barcode_search_screen.dart` |
| Likes | Lister les produits likés, retirer un like en glissant la carte | `lib/screens/liked_products.dart` |
| Détail | Afficher le détail d'un produit, le liker ou le disliker | `lib/screens/detail_screen.dart` |

## API utilisée

- **Nom :** Open Food Facts
- **Documentation :** https://openfoodfacts.github.io/openfoodfacts-server/api/ref-v3/
- **Clé nécessaire :** Non. L'API Open Food Facts est publique et gratuite en lecture. Elle demande seulement un en-tête `User-Agent` qui identifie l'application (`FoodApp/1.0`).

| Méthode | Endpoint | Utilisé dans |
|---------|----------|--------------|
| GET | `/api/v3/product/{code}?fields=...&lc=fr` | `lib/services/product_service.dart` (`fetchProduct`, `fetchProducts`) |

`fetchProduct(code)` récupère un produit par son code-barres. `fetchProducts()` appelle `fetchProduct` en parallèle (`Future.wait`) pour une liste de codes-barres définie dans le service. Le paramètre `fields` limite la réponse aux champs utiles (nom, marque, image, Nutri-Score, nutriments, ingrédients).

## Architecture

```
lib/
├── main.dart
├── models/
│   └── product.dart
├── services/
│   └── product_service.dart
├── providers/
│   └── liked_provider.dart
├── screens/
│   ├── home_screen.dart
│   ├── product_list_screen.dart
│   ├── barcode_search_screen.dart
│   ├── liked_products.dart
│   └── detail_screen.dart
└── widgets/
    └── product_card.dart
```

**État global :** un seul `ChangeNotifier`, `LikedModel` (`lib/providers/liked_provider.dart`), fourni à toute l'application dans `main.dart`. Il contient les produits likés, rangés par code-barres, et expose `items`, `count`, `isLiked()`, `add()` et `remove()`.

- **Écran détail** : lit l'état avec `context.watch` pour colorer le bouton 👍, et le modifie avec `context.read` (`add` / `remove`) au clic.
- **Écran Likes** : lit l'état avec `context.watch` pour afficher la liste et le compteur, et le modifie avec `context.read().remove()` quand on glisse une carte.

Le dislike, lui, reste un état local à l'écran détail (`setState`).

## Respect des exigences

| N° | Exigence | Où dans le code | Remarque |
|----|----------|-----------------|----------|
| E1 | 4 à 5 écrans minimum | `lib/screens/` : `home_screen`, `product_list_screen`, `barcode_search_screen`, `liked_products`, `detail_screen` | 5 écrans |
| E2 | Liste issue d'un webservice | `product_list_screen.dart`, `FutureBuilder` + `ListView.builder` | Indicateur de chargement (`CircularProgressIndicator`) et message « Erreur de chargement » en cas d'échec |
| E3 | Écran de détail pour chaque élément | `detail_screen.dart` | Le `Product` sélectionné est passé au constructeur `ProductDetailScreen(product: ...)` |
| E4 | État global avec Provider | `providers/liked_provider.dart`, fourni dans `main.dart` | Liste des produits likés, lue et modifiée depuis l'écran détail et l'écran Likes |
| E5 | Layouts | `detail_screen.dart`, `product_card.dart`, `liked_products.dart` | Contenu défilant (`ListView`), textes tronqués (`maxLines` + `ellipsis`), images de taille fixe, `SafeArea` pour les boutons du bas |
| E6 | Stateful widget qui modifie le rendu | `detail_screen.dart` (dislike), `home_screen.dart` (onglet actif) | Le bouton 👎 se remplit et devient rouge ; l'onglet sélectionné change l'écran affiché |
| E7 | Navigation | `widgets/product_card.dart` (`Navigator.push`), `home_screen.dart` (`NavigationBar`) | Le produit cliqué est transmis à l'écran détail, depuis la liste, la recherche ou les likes |

## Installation et lancement

Prérequis : Flutter 3.50.1.

```bash
git clone https://github.com/eliotpp1/2627-ESGI-M2-IW-Flutter.git
cd 2627-ESGI-M2-IW-Flutter
flutter pub get
flutter run
```


## Difficultés rencontrées

- **Hot reload et état :** après l'ajout d'une variable dans un `State` ou d'un Provider dans `main.dart`, le hot reload provoquait des erreurs (`Null is not a subtype of TextEditingController`, `ProviderNotFoundException`). Solution : faire un hot restart, car le hot reload ne relance ni `main()` ni l'initialisation des `State` existants.

## Pistes d'amélioration
