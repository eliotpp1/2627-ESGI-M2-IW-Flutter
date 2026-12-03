# Mordu — Règles d'usage du logo

## 1. Le logo

- **Idée :** le o de « mordu » porte la trace d'une bouchée. Le symbole est une lettre du nom, il suffit donc seul comme icône.
- **Versions :**

| Version | Usage | Fichier |
|---------|-------|---------|
| Horizontale (principale) | En-têtes, site, documents | `mordu-horizontal.svg` |
| Empilée | Formats carrés, écran de démarrage | `mordu-stacked.svg` |
| Symbole | Icône d'app, avatar, favicon | `mordu-symbol.svg` |
| Symbole petite taille | En dessous de 32 px | `mordu-symbol-small-tomate.svg`, `icons/favicon.*` |

- **Fonds sombres :** `mordu-horizontal-reversed.svg` (lettres blanches, o tomate) et `mordu-symbol-reversed.svg` (anneau blanc, légèrement aminci pour compenser l'effet de grossissement du blanc sur fond sombre).
- **Une couleur :** versions `-black` et `-white`, pour l'impression en une teinte, la gravure ou les tampons.

## 2. Zone de protection

Garder autour du logo un espace libre égal à **la moitié de la largeur du o**, de tous les côtés. Cet espace grandit et rétrécit avec le logo.

## 3. Taille minimale

| Version | Écran | Impression |
|---------|-------|------------|
| Horizontale | 96 px de large | 25 mm de large |
| Symbole | 32 px (version normale), 16 px (version petite taille) | 6 mm |

## 4. Couleurs

| Nom | HEX | RGB | CMYK (approx.) | Rôle |
|-----|-----|-----|----------------|------|
| Tomate | `#D9402A` | 217, 64, 42 | 0, 71, 81, 15 | Le o croqué, fond de l'icône d'app |
| Encre | `#241A16` | 36, 26, 22 | 0, 28, 39, 86 | Les lettres du nom, textes |
| Crème | `#FFF4E5` | 255, 244, 229 | 0, 4, 10, 0 | Fonds doux |

Les valeurs CMYK sont des conversions directes, à faire valider par l'imprimeur. Pour une teinte Pantone, comparer sur un nuancier : la plus proche est autour de 7417 C.

**Contrastes :** Tomate sur blanc 4,45:1 · Tomate sur crème 4,10:1 · Encre sur crème 15,65:1. Le Tomate convient au logo et aux gros titres, mais pas aux textes courants de petite taille : utiliser l'Encre pour ceux-là.

**Associations autorisées :** couleur sur blanc ou crème · symbole blanc sur Tomate · version inversée sur Encre · noir sur blanc.

## 5. Typographie

Le nom « mordu » n'est pas écrit avec une police : chaque lettre est dessinée en formes vectorielles. Il n'y a donc pas de licence de police à gérer, et il ne faut jamais retaper le nom au clavier pour le remplacer.

Dans l'application, garder la police par défaut de Material (Roboto sur Android, San Francisco sur iOS).

## 6. À ne pas faire

- Déformer, étirer ou faire pivoter le logo.
- Changer la couleur du o ou utiliser des couleurs hors de la palette.
- Ajouter une ombre, un contour, un dégradé ou un effet.
- Croquer une autre lettre, ou ajouter une deuxième bouchée.
- Mettre le symbole à côté de la version horizontale : la bouchée apparaîtrait deux fois.
- Poser le logo sur une photo chargée sans fond uni.

## 7. Fichiers

- `*.svg` : fichiers maîtres, à utiliser en priorité.
- `png/` : versions PNG en 1200 px.
- `icons/` : favicon, icônes web et PWA, icône d'app 1024 px, et `head-snippet.html` à coller dans le `<head>` d'une page web.
- `presentation.html` et `slides/` : planche de présentation avec mises en situation.
