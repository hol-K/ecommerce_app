# 🛍️ Shop — Application e-commerce Flutter (Riverpod)

Application e-commerce mobile réalisée avec **Flutter** et **Riverpod** pour la gestion d'état, dans le cadre de la validation de compétences en state management.

## ✨ Fonctionnalités

- **Catalogue produits** — liste (grille) + page détail
- **Panier** — ajout, suppression, incrément/décrément de quantité, total en temps réel
- **Favoris** — persistés localement (survivent au redémarrage de l'app)
- **Filtrage & tri** — par catégorie, recherche texte, tri par prix/note
- **Profil utilisateur** — écran mocké avec statistiques (favoris, panier)
- **Bonus** — micro-animation sur le bouton "ajouter au panier"

## 🏗️ Architecture

Le projet suit une architecture en couches, pour séparer strictement la logique métier de l'affichage :

```
lib/
├── models/          # Classes de données immuables (Product, CartItem)
├── repositories/     # Accès aux données (ProductRepository / MockProductRepository)
├── providers/        # Toute la logique métier Riverpod (state management)
├── screens/           # Écrans (une route = un écran)
├── widgets/           # Composants réutilisables (ProductCard, FilterBar, CartItemTile)
└── utils/              # Fonctions utilitaires (formatage de devise)
```

**Règle suivie** : un widget ne contient jamais de logique métier. Il lit un provider (`ref.watch`) et déclenche des actions via un notifier (`ref.read(...notifier)`). Toute la logique de filtrage, de calcul du panier ou de persistance vit dans `lib/providers/`, jamais dans les écrans.

Les données produits sont mockées via un fichier JSON local (`assets/data/products.json`), lu par `MockProductRepository` derrière un `Future.delayed` qui simule la latence d'une vraie API. Comme le reste de l'app dépend uniquement de l'interface `ProductRepository`, brancher une vraie API plus tard ne demanderait de changer qu'une seule classe.

## 🧩 Providers Riverpod

L'application utilise **exclusivement Riverpod**, avec au moins 5 providers distincts et plusieurs types différents :

| Provider | Type | Rôle |
|---|---|---|
| `productsProvider` | `FutureProvider<List<Product>>` | Charge le catalogue de façon asynchrone, exposé en `AsyncValue` (loading/data/error) |
| `categoryFilterProvider` | `StateProvider<String>` | Catégorie sélectionnée pour le filtrage |
| `sortOptionProvider` | `StateProvider<SortOption>` | Critère de tri sélectionné |
| `searchQueryProvider` | `StateProvider<String>` | Texte de recherche en direct |
| `filteredProductsProvider` | `Provider<AsyncValue<List<Product>>>` | Provider dérivé combinant catalogue + filtre + tri + recherche |
| `cartProvider` | `StateNotifierProvider<CartNotifier, List<CartItem>>` | Gère le panier (ajout, suppression, quantités) |
| `cartTotalProvider` / `cartItemCountProvider` | `Provider` | Valeurs dérivées du panier (total, nombre d'articles) |
| `favoritesProvider` | `StateNotifierProvider<FavoritesNotifier, Set<int>>` | Gère les favoris, **persistés via `SharedPreferences`** |
| `favoriteProductsProvider` | `Provider` | Croise les ids favoris avec le catalogue pour l'écran Favoris |
| `userProfileProvider` | `Provider<UserProfile>` | Profil utilisateur mocké |
| `productByIdProvider` | `Provider.family<Product?, int>` | Récupère un produit précis pour l'écran détail |

Chaque écran (`CatalogScreen`, `CartScreen`, `FavoritesScreen`, `ProductDetailScreen`, `ProfileScreen`) utilise `ConsumerWidget`/`ConsumerStatefulWidget` et gère les trois états d'un `AsyncValue` via `.when(loading:, error:, data:)`, avec un état vide dédié et un bouton "Réessayer" en cas d'erreur.

## 🚀 Lancer le projet

```bash
flutter pub get
flutter run
```

Pour lancer les tests unitaires (logique du panier) :

```bash
flutter test
```

## 📦 Dépendances principales

- `flutter_riverpod` — state management
- `shared_preferences` — persistance locale des favoris
- `intl` — formatage des prix (FCFA)

## 📌 Pistes d'amélioration

- Remplacer `MockProductRepository` par un vrai appel HTTP (`http`/`dio`)
- Authentification réelle pour `userProfileProvider`
- Persistance du panier (actuellement en mémoire uniquement, se réinitialise à la fermeture de l'app)
- Tests de widgets en complément des tests unitaires du panier

---

Réalisé par Cédric — étudiant en développement web & mobile, Cotonou, Bénin 🇧🇯
