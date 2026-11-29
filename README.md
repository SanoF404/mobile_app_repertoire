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

### Limites de requêtes et pagination (Phase 3B)

L'API limite chaque corps HTTP à 32 Kio et renvoie `413` (`request_too_large`) au-delà. Le reverse proxy de production doit appliquer une limite équivalente avant de transmettre les requêtes ; aucun proxy ni réglage de proxy n'est fourni dans ce dépôt.

Les protections REST sont stockées dans `api_rate_events` dans la même base SQLite que l'API : `/login` accepte au plus 30 tentatives par IP sur 5 minutes et 5 échecs par identifiant normalisé + IP sur 15 minutes ; une connexion réussie efface les échecs de cette combinaison. `/signup` accepte 5 inscriptions par IP sur 15 minutes et 20 sur 24 heures. La création REST accepte 30 contacts par utilisateur et par minute, avec un quota de 5 000 contacts par compte. Les limites temporaires répondent `429` avec `Retry-After` ; le quota répond `409` (`contact_quota_reached`). Aucun verrouillage permanent de compte n'est appliqué.

Les clés des compteurs sont des HMAC, pas des adresses IP ou identifiants en clair. Les événements expirés sont purgés lors des écritures et conservés au plus 24 heures. En cas de contention SQLite, la requête échoue rapidement avec `503` au lieu d'attendre longtemps. Les compteurs sont partagés entre workers utilisant le même fichier SQLite d'une instance. Plusieurs serveurs avec des bases séparées ne partagent pas leurs compteurs : cette approche ne fournit pas de limitation distribuée multi-serveurs.

Par défaut, l'API utilise l'adresse de connexion directe et ignore `X-Forwarded-For`. Derrière un proxy, configurez le serveur ASGI (par exemple Uvicorn `--forwarded-allow-ips`) uniquement avec les adresses des proxies réellement de confiance et assurez-vous que le proxy remplace les en-têtes transmis. Ne faites pas confiance à ces en-têtes venant directement de clients.

### Sessions JWT (Phase 3C-1)

Chaque JWT émis est lié à une session enregistrée dans la table additive `sessions`. Seule l'empreinte HMAC du `jti` est stockée, jamais le jeton complet. Les requêtes protégées consultent cette session ; une révocation prend effet immédiatement. `POST /logout` révoque la session de l'appareil courant et renvoie `204`. Les anciens JWT, émis avant l'ajout du `jti`, ne sont plus acceptés : les utilisateurs doivent se reconnecter après déploiement. La suppression locale du jeton Flutter est toujours effectuée même si le serveur ne répond pas ; dans ce cas la session serveur peut rester active jusqu'à son expiration de 12 heures. Un incident SQLite lors de la validation ou de la révocation produit `503` et l'API refuse l'accès protégé. Le nettoyage des sessions expirées se fait par lots bornés lors de l'émission de nouvelles sessions. Comme les autres données SQLite, les sessions ne sont partagées qu'entre workers utilisant le même fichier ; plusieurs serveurs à bases indépendantes ne partagent pas cet état.

`GET /personnes` accepte `limit` (défaut 50, plage 1–100), `offset` (défaut 0) et `q` (recherche globale dans les contacts du propriétaire). La réponse reste une liste d'objets Contact et contient `X-Total-Count`. Le tri est déterministe par nom, prénom et identifiant ; une page vide renvoie `200` et `[]`. Le filtre `owner_id` s'applique à la recherche, au total et aux résultats. L'index de tri est ajouté de façon additive. Dans le mode SQLite local, la recherche et la pagination sont exécutées localement dans la base de l'appareil ; il n'y a pas de rate limiting ni de compte.

PowerShell :

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install --require-hashes -r requirements.lock
pip install -r requirements-dev.txt
$env:APP_ENV = "development"
$env:JWT_SECRET = "mettez-un-secret-aleatoire"
uvicorn main:app --reload
```

Bash :

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install --require-hashes -r requirements.lock
pip install -r requirements-dev.txt
export JWT_SECRET="mettez-un-secret-aleatoire"
export APP_ENV=development
uvicorn main:app --reload
```

Documentation : http://127.0.0.1:8000/docs. Les mots de passe sont hachés (PBKDF2), `POST /login` renvoie un jeton JWT et toutes les routes `/personnes` exigent `Authorization: Bearer <jeton>` (401 sinon). Chaque contact appartient à son utilisateur.

`APP_ENV` est obligatoire et accepte uniquement `development`, `test` ou `production`. En développement et en test, une clé locale est utilisée si `JWT_SECRET` est absent. En production, fournir une clé aléatoire d’au moins 32 octets ; l’API refuse les clés dont l’entropie estimée est inférieure à 128 bits. Générez-la avec `python -c "import secrets; print(secrets.token_urlsafe(32))"` et stockez-la dans le gestionnaire de secrets de l’environnement. La clé de développement est refusée en production.

Les versions de production sont verrouillees avec empreintes dans `backend/requirements.lock` : `python -m pip install --require-hashes -r requirements.lock`. Pour les tests : `python -m pip install --require-hashes -r requirements.lock`, puis `python -m pip install -r requirements-dev.txt`. Pour regenerer le verrou apres une mise a jour des contraintes : `python -m pip install pip-tools`, puis depuis `backend`, `python -m piptools compile --generate-hashes --output-file requirements.lock requirements.txt`.

`POST /signup` accepte aussi `prenom` et `nom` pour enregistrer les informations saisies dans l'application. Ces champs restent facultatifs pour préserver la compatibilité avec les clients existants. Les migrations ajoutent ces colonnes aux comptes existants sans modifier leurs données.

Les numéros de téléphone restent globalement uniques. L'API et SQLite local conservent le format saisi et indexent aussi sa forme normalisée (chiffres seuls). Lors d'une migration, si des numéros existants deviennent identiques après normalisation, le démarrage s'arrête et indique les lignes concernées ; aucune ligne n'est supprimée ou modifiée par cette migration interrompue.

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

En debug seulement, HTTP peut être activé explicitement pour une adresse locale autorisée : `flutter run --dart-define=API_URL=http://10.0.2.2:8000 --dart-define=ALLOW_INSECURE_LOCAL_API=true` (Windows ou Chrome : remplacez l’URL par `http://127.0.0.1:8000`). Les versions release refusent toujours HTTP ; fournissez une URL HTTPS.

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
