# Configuration de l'API Google Lens pour MecaLens

## Instructions pour activer l'API Google Lens

### 1. Obtenir une clé API Google Cloud Vision

1. Allez sur [Google Cloud Console](https://console.cloud.google.com/)
2. Créez un nouveau projet ou sélectionnez un projet existant
3. Activez l'API **Cloud Vision API** :
   - Allez dans "APIs & Services" > "Library"
   - Recherchez "Cloud Vision API"
   - Cliquez sur "Enable"

### 2. Créer une clé API

1. Allez dans "APIs & Services" > "Credentials"
2. Cliquez sur "Create Credentials" > "API Key"
3. Copiez votre clé API

### 3. Configurer la clé dans l'application

Ouvrez `ScannerView.swift` et remplacez la ligne suivante :

```swift
private let apiKey = "YOUR_GOOGLE_LENS_API_KEY"
```

Par votre clé API :

```swift
private let apiKey = "VOTRE_CLE_API_ICI"
```

### 4. Alternative : Utilisation de la reconnaissance locale

Si vous ne souhaitez pas utiliser l'API Google Lens, l'application utilise automatiquement le **Vision Framework** d'Apple pour la reconnaissance d'images. Cette fonctionnalité fonctionne hors ligne et ne nécessite pas de clé API.

### 5. Permissions requises

Les permissions suivantes sont déjà configurées dans le projet :
- **Caméra** : Pour capturer des photos
- **Galerie photo** : Pour sélectionner des images existantes

### Notes importantes

- L'API Google Cloud Vision est payante après un certain nombre de requêtes gratuites
- La reconnaissance locale (Vision Framework) est gratuite mais moins précise
- L'application bascule automatiquement sur la reconnaissance locale si l'API n'est pas disponible

