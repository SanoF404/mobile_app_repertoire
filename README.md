# Peopleo Contacts

Application de répertoire de contacts : Flutter (Provider, bilingue français-arabe) et API FastAPI protégée par JWT.

## Architecture

Chaque fichier a une seule responsabilité : les écrans gardent l'état et la logique, les widgets s'occupent de l'affichage.

```
mobile/
├── lib/
│   ├── main.dart                     point d'entrée (choix du dépôt, runApp)
│   ├── app/
│   │   ├── peopleo_app.dart          MaterialApp, providers, thème, langues
│   │   ├── repository_config.dart    SQLite ou REST selon --dart-define
│   │   └── auth_gate.dart            jeton présent -> liste, sinon connexion
│   ├── routes/                       route_names.dart, app_routes.dart
│   ├── l10n/                         app_fr.arb, app_ar.arb (+ fichiers générés)
│   ├── theme/app_theme.dart
│   ├── models/                       contact.dart, contact_validator.dart
│   ├── providers/                    contacts_model.dart, locale_model.dart
│   ├── services/
│   │   ├── contact_repository.dart   contrat (classe abstraite)
│   │   ├── sqlite_repository.dart    dépôt local (sqflite)
│   │   ├── rest_repository.dart      dépôt distant (API FastAPI)
│   │   ├── database_helper.dart      ouverture et création de la base
│   │   ├── auth_service.dart         connexion, jeton JWT, déconnexion sur 401
│   │   └── exceptions.dart
│   ├── screens/                      home, add_contact, detail, login, sign_up
│   └── widgets/
│       ├── contact_card.dart, contact_avatar.dart
│       ├── common/                   neumorphic_text_field, show_error_snack_bar
│       ├── dialogs/                  confirm_delete_dialog
│       ├── home/                     app bar, recherche, compteur, états, liste
│       ├── detail/                   en-tête et boutons du détail
│       ├── contact_form/             champs et bouton du formulaire
│       └── auth/                     éléments des écrans de connexion et d'inscription
├── test/
└── pubspec.yaml
backend/                              FastAPI + SQLite (indépendant de l'application)
```

- `ContactsModel` (Provider) observe un `ContactRepository` injecté : SQLite ou REST, sans changer le reste du code.
- Un contact est un objet `Contact` (`id`, `prenom`, `nom`, `telephone`) avec `copyWith`, `fromJson` et `toJson`.
- Recherche : le nom est comparé sans tenir compte de la casse, le téléphone sur ses chiffres seulement.
- Doublon : les numéros sont comparés après normalisation avant l'ajout et la modification (et `UNIQUE` en base).

## API FastAPI

PowerShell :

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt -r requirements-dev.txt
$env:JWT_SECRET = "mettez-un-secret-aleatoire"
uvicorn main:app --reload
```

Bash :

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt -r requirements-dev.txt
export JWT_SECRET="mettez-un-secret-aleatoire"
uvicorn main:app --reload
```

Documentation : http://127.0.0.1:8000/docs. Les mots de passe sont hachés (PBKDF2), `POST /login` renvoie un jeton JWT et toutes les routes `/personnes` exigent `Authorization: Bearer <jeton>` (401 sinon). Chaque contact appartient à son utilisateur.

| Cas | Code |
| --- | --- |
| Numéro déjà utilisé | 400 « Ce numéro existe déjà » |
| Contact inconnu | 404 |
| Jeton absent, invalide ou expiré | 401 |

## Application Flutter

```powershell
cd mobile
flutter pub get
flutter gen-l10n
flutter run
```

Deux modes de stockage :

| Commande | Stockage |
| --- | --- |
| `flutter run` | API FastAPI avec connexion JWT (jeton dans `flutter_secure_storage`) |
| `flutter run --dart-define=REPOSITORY=sqlite` | Base SQLite locale (Android/iOS), sans compte |

L'émulateur Android joint l'API via `http://10.0.2.2:8000`. Pour Windows ou Chrome : `--dart-define=API_URL=http://127.0.0.1:8000`.

Gestion des erreurs : réseau coupé, délai dépassé (10 s), doublon et 401 (déconnexion automatique vers l'écran de connexion) affichent un message traduit, sans plantage.

## Tests

```powershell
cd mobile
flutter analyze
flutter test
cd ..\backend
python -m pytest -q
```

## Application signée (Android)

```powershell
keytool -genkey -v -keystore $HOME\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Vérifier que `mobile/android/app/src/main/AndroidManifest.xml` déclare `<uses-permission android:name="android.permission.INTERNET"/>` (absente par défaut en release) et lancer la version release avec une adresse d'API en HTTPS ou accessible depuis l'appareil (`--dart-define=API_URL=...`).

Créer `mobile/android/key.properties` (jamais dans Git) avec `storePassword`, `keyPassword`, `keyAlias` et `storeFile`, puis référencer ce fichier dans `mobile/android/app/build.gradle.kts` (bloc `signingConfigs`).

```powershell
flutter build appbundle --release   # AAB signé pour le Play Store
flutter build apk --release         # APK pour tester avec adb install
```

## Captures d'écran

Ajouter ici les captures (connexion, liste, ajout, détail, arabe en RTL) dans `docs/captures/`.

## Jalons Git

Un tag par étape du barème, par exemple : `git tag etape-12 -m "Persistance SQLite"`, puis `git push --tags`.
