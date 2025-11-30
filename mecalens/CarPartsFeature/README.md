# CarPartsFeature - Bibliothèque de Pièces Automobiles

## 📋 Vue d'ensemble

Ce module fournit une bibliothèque complète de pièces automobiles pour l'application MecaLens. Il permet de :
- Afficher toutes les pièces dans une grille responsive
- Rechercher et filtrer les pièces par nom, catégorie, tags ou description
- Voir les détails de chaque pièce avec images, descriptions et fiches éducatives
- Gérer les favoris
- Naviguer de manière fluide entre les vues

## 📁 Structure des fichiers

```
CarPartsFeature/
├── Models/
│   ├── CarPart.swift              # Modèle de données pour une pièce
│   └── CarPart+Preview.swift      # Données de prévisualisation
├── Repositories/
│   └── CarPartRepository.swift    # Chargement et gestion des pièces
├── ViewModels/
│   ├── PartsGridViewModel.swift   # ViewModel pour la grille
│   ├── PartDetailViewModel.swift  # ViewModel pour le détail
│   └── FavoritesViewModel.swift   # ViewModel pour les favoris
├── Views/
│   ├── PartsGridView.swift        # Vue principale (grille)
│   ├── PartDetailView.swift       # Vue de détail d'une pièce
│   ├── FavoritesView.swift        # Vue des favoris
│   └── Components/
│       └── TagView.swift          # Composant pour afficher les tags
├── Stores/
│   └── FavoritesStore.swift       # Persistance des favoris (UserDefaults)
├── Utilities/
│   ├── ImageLoader.swift          # Chargement et cache des images
│   └── ShareSheet.swift           # Partage de pièces
└── Resources/
    ├── carparts.json              # Fichier JSON contenant toutes les pièces
    └── *.lproj/                   # Fichiers de localisation
```

## 🚀 Installation et Configuration

### 1. Placer le fichier JSON

Le fichier `carparts.json` doit être placé dans le bundle de l'application :

1. Dans Xcode, glissez-déposez `carparts.json` dans votre projet
2. Assurez-vous qu'il est inclus dans le target "mecaLens1"
3. Vérifiez qu'il est dans "Copy Bundle Resources" (Build Phases)

**Chemin recommandé :** `mecaLens/CarPartsFeature/Resources/carparts.json`

### 2. Placer les images

Les images doivent être organisées dans le dossier `carParts/pieces/` :

```
mecaLens/
└── carParts/
    └── pieces/
        ├── moteur/
        │   └── alternateur/
        │       ├── alternateurgeneral.webp
        │       └── altpeugeot206.webp
        ├── radiateur/
        │   └── radiateur en aluminium/
        │       └── téléchargement (1).jpeg
        └── ...
```

**Important :** Les chemins dans `carparts.json` doivent correspondre aux chemins relatifs depuis `carParts/pieces/`.

**Exemple dans JSON :**
```json
{
  "images": [
    "moteur/alternateur/alternateurgeneral.webp",
    "moteur/alternateur/altpeugeot206.webp"
  ]
}
```

### 3. Génération automatique du JSON

Un script Swift est disponible pour générer automatiquement le JSON depuis les dossiers :

```bash
cd "/Users/macmini6/Downloads/mecaLens1 2"
swift mecaLens/Scripts/GenerateCarPartsJSON.swift
```

Ce script :
- Scanne tous les sous-dossiers de `carParts/pieces/`
- Génère des descriptions éducatives pour chaque type de pièce
- Crée les tags appropriés
- Génère le fichier `carparts.json` complet

## 🔌 Intégration dans l'application

### Utilisation dans BibliothequeView

La bibliothèque est déjà intégrée dans `BibliothequeView.swift` :

```swift
struct BibliothequeView: View {
    @EnvironmentObject var theme: ThemeManager
    @Binding var selectedTab: DashboardView.TabItem
    
    @StateObject private var repository = CarPartRepository()
    @StateObject private var favoritesStore = FavoritesStore()
    
    var body: some View {
        PartsGridView(repository: repository, favoritesStore: favoritesStore)
            .environmentObject(theme)
    }
}
```

### Utilisation standalone

Vous pouvez aussi utiliser `PartsGridView` directement :

```swift
import SwiftUI

struct MyView: View {
    var body: some View {
        PartsGridView()
    }
}
```

## 📊 Format du JSON

Chaque pièce dans `carparts.json` suit ce format :

```json
{
  "id": "moteur-alternateur-alternateur",
  "name": "Alternateur",
  "category": "Moteur",
  "shortDescription": "L'alternateur convertit l'énergie mécanique...",
  "longDescription": "L'alternateur convertit l'énergie mécanique...\n\n**Spécifications techniques:**\n• Tension: 12V ou 24V\n• ...",
  "tags": ["moteur", "électrique"],
  "images": [
    "moteur/alternateur/alternateurgeneral.webp",
    "moteur/alternateur/altpeugeot206.webp"
  ],
  "lastUpdated": "2025-11-30T21:38:24Z"
}
```

### Champs requis

- `id` : Identifiant unique (généré automatiquement)
- `name` : Nom de la pièce
- `category` : Catégorie (Moteur, Refroidissement, Système électrique, etc.)
- `shortDescription` : Description courte (1-2 phrases)
- `longDescription` : Description détaillée avec spécifications et entretien
- `tags` : Tableau de tags pour la recherche
- `images` : Tableau de chemins relatifs vers les images
- `lastUpdated` : Date ISO8601 (optionnel, pour badge "nouveau")

## 🎨 Personnalisation

### Thème

Les vues utilisent `ThemeManager` via `@EnvironmentObject`. Assurez-vous de le passer :

```swift
PartsGridView()
    .environmentObject(theme)
```

### Localisation

Les chaînes de caractères utilisent `LocalizedStringKey`. Ajoutez vos traductions dans :

- `Resources/fr.lproj/Localizable.strings`
- `Resources/en.lproj/Localizable.strings`
- `Resources/ar.lproj/Localizable.strings`

## 🔍 Fonctionnalités

### Recherche

La recherche filtre par :
- Nom de la pièce
- Catégorie
- Tags
- Description courte
- Description longue

### Favoris

Les favoris sont persistés localement via `UserDefaults` dans `FavoritesStore`.

### Images

Les images sont chargées depuis :
1. Le dossier `carParts/pieces/` (chemin relatif)
2. Le bundle (si dans Assets)
3. URLs (si commence par "http")
4. Le dossier Documents/Admin (fallback)

## 📱 Prévisualisation

Des previews SwiftUI sont disponibles pour tester sans données réelles :

```swift
#Preview("Parts grid") {
    let repository = CarPartRepository()
    repository.inject(parts: CarPart.samples)
    let favorites = FavoritesStore(defaults: .init(suiteName: "Preview") ?? .standard)
    return PartsGridView(repository: repository, favoritesStore: favorites)
}
```

## 🛠️ Chargement depuis un dossier Admin (Optionnel)

Pour charger `carparts.json` depuis un dossier local "Admin" dans Documents :

1. Créez le dossier : `Documents/Admin/`
2. Placez `carparts.json` dedans
3. Le repository le chargera automatiquement en priorité

## 🔥 Chargement depuis Firebase/Remote (Optionnel)

Pour charger depuis une URL distante :

```swift
let repository = CarPartRepository()
if let url = URL(string: "https://votre-serveur.com/carparts.json") {
    try await repository.reload(from: url)
}
```

## 📝 Notes importantes

1. **Performance** : Les images sont mises en cache automatiquement
2. **Taille des images** : Recommandé max 2MB par image pour de bonnes performances
3. **Import massif** : Utilisez le script de génération pour créer le JSON automatiquement
4. **Badge "Nouveau"** : Les pièces ajoutées dans les 21 derniers jours affichent un badge

## 🐛 Dépannage

### Les images ne s'affichent pas

1. Vérifiez que les chemins dans JSON correspondent aux fichiers
2. Vérifiez que les fichiers sont dans `carParts/pieces/`
3. Vérifiez les permissions de lecture

### Le JSON ne se charge pas

1. Vérifiez que `carparts.json` est dans "Copy Bundle Resources"
2. Vérifiez le nom du fichier (doit être exactement "carparts.json")
3. Vérifiez le format JSON (valide)

### La recherche ne fonctionne pas

1. Vérifiez que `PartsGridViewModel` est bien initialisé
2. Vérifiez que `searchText` est bien lié au `searchable` modifier

## 📚 Exemples d'utilisation

### Filtrer par catégorie

```swift
let filtered = repository.parts.filter { $0.category == "Moteur" }
```

### Obtenir une pièce par ID

```swift
if let part = repository.parts.first(where: { $0.id == "mon-id" }) {
    // Utiliser la pièce
}
```

### Ajouter aux favoris

```swift
favoritesStore.toggle(id: part.id)
```

## 🎯 Prochaines améliorations possibles

- [ ] Filtrage par catégorie dans l'UI
- [ ] Tri (nom, date, catégorie)
- [ ] Mode liste/grille
- [ ] Export PDF des fiches
- [ ] Partage de collections de pièces
- [ ] Historique de consultation

## 📄 Licence

Ce code fait partie de l'application MecaLens.
