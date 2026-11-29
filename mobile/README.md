# Peopleo – Application mobile de gestion de contacts

<p align="center">

**Une application mobile multilingue pour gérer efficacement ses contacts.**

Développée avec Flutter et Dart.

</p>

---

## 1. Présentation du projet

**Peopleo** est une application mobile de gestion de contacts développée avec **Flutter** et **Dart**.

Elle permet aux utilisateurs de gérer leur répertoire à travers une interface simple, organisée et adaptée aux appareils mobiles.

L'application propose deux modes d'accès aux données :

- **Mode local :** stockage et gestion des contacts dans une base de données SQLite.
- **Mode distant :** communication avec une API REST pour accéder aux données stockées côté serveur.

L'architecture repose sur une séparation entre l'interface utilisateur, la gestion de l'état, les services et les sources de données.

## 2. Fonctionnalités principales

### Gestion des contacts

- Ajouter un nouveau contact.
- Consulter les informations d'un contact.
- Modifier un contact existant.
- Supprimer un contact après confirmation.
- Rechercher des contacts.
- Afficher les contacts avec un système de pagination.
- Vérifier les informations saisies.
- Empêcher les doublons de numéros de téléphone selon les règles de stockage.

### Authentification

- Création d'un compte utilisateur.
- Connexion à l'application.
- Gestion du jeton d'authentification JWT.
- Stockage sécurisé du jeton sur l'appareil.
- Déconnexion et suppression locale du jeton.

### Internationalisation

L'application prend en charge deux langues :

- Français 🇫🇷
- Arabe 🇹🇳

L'interface s'adapte à la langue sélectionnée, notamment à travers la prise en charge du sens d'écriture RTL pour l'arabe.

### Deux modes de stockage

| Mode | Technologie | Description |
| --- | --- | --- |
| Local | SQLite | Gestion des contacts dans une base locale. |
| Distant | API REST | Gestion des contacts à travers des requêtes HTTP vers le serveur. |

## 3. Technologies utilisées

| Technologie | Utilisation |
| --- | --- |
| Flutter | Développement de l'application mobile |
| Dart | Langage de programmation |
| Provider | Gestion de l'état de l'application |
| SQLite / sqflite | Stockage local des contacts |
| HTTP | Communication avec l'API REST |
| Flutter Secure Storage | Stockage sécurisé du jeton JWT |
| FastAPI | API backend utilisée en mode distant |
| ARB / Flutter Localizations | Gestion des traductions |
| Material Design 3 | Construction de l'interface utilisateur |

## 4. Architecture du projet

Le code source est organisé de manière modulaire afin de séparer les responsabilités.

```text
lib/
│
├── main.dart
│
├── app/
│   ├── auth_gate.dart
│   ├── peopleo_app.dart
│   └── repository_config.dart
│
├── l10n/
│   ├── app_fr.arb
│   ├── app_ar.arb
│   ├── app_localizations.dart
│   └── error_messages.dart
│
├── models/
│   ├── contact.dart
│   ├── contact_validator.dart
│   └── password_validator.dart
│
├── providers/
│   ├── contacts_model.dart
│   └── locale_model.dart
│
├── routes/
│   ├── app_routes.dart
│   └── route_names.dart
│
├── screens/
│   ├── add_contact_screen.dart
│   ├── detail_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   └── sign_up_screen.dart
│
├── services/
│   ├── auth_service.dart
│   ├── contact_repository.dart
│   ├── database_helper.dart
│   ├── exceptions.dart
│   ├── rest_repository.dart
│   └── sqlite_repository.dart
│
├── theme/
│   └── app_theme.dart
│
└── widgets/
    ├── auth/
    ├── common/
    ├── contact_form/
    ├── detail/
    ├── dialogs/
    └── home/
```

### Rôle des principaux dossiers

- **app/** : initialisation et configuration globale de l'application.
- **models/** : représentation des données et validation.
- **providers/** : gestion de l'état et notification des composants.
- **routes/** : centralisation de la navigation.
- **screens/** : écrans principaux de l'application.
- **services/** : accès aux données, authentification et communication avec les sources de données.
- **widgets/** : composants graphiques réutilisables.
- **l10n/** : traductions françaises et arabes.
- **theme/** : couleurs, styles et apparence générale.

## 5. Architecture d'accès aux données

Peopleo utilise une abstraction de dépôt (*Repository Pattern*) pour séparer la logique métier de l'implémentation du stockage.

```text
              Application Flutter
                      |
                      v
              ContactsModel
                      |
                      v
             ContactRepository
                      |
             +--------+--------+
             |                 |
             v                 v
      SQLiteRepository   RestRepository
             |                 |
             v                 v
        Base SQLite        API REST
                               |
                               v
                         Serveur FastAPI
```

Cette organisation permet de sélectionner une source de données sans modifier directement les écrans qui utilisent les contacts.

### Mode SQLite

Le dépôt SQLite utilise `sqflite` pour effectuer les opérations de création, lecture, modification et suppression des contacts.

### Mode REST

Le dépôt REST communique avec le serveur à travers des requêtes HTTP.

Les opérations principales utilisent :

- `GET` : récupération des contacts.
- `POST` : création d'un contact.
- `PUT` : modification d'un contact.
- `DELETE` : suppression d'un contact.

Les requêtes nécessitant une authentification transmettent le jeton JWT.

## 6. Gestion de l'état

Le projet utilise **Provider** pour gérer l'état de l'application.

Deux principaux modèles sont utilisés :

- `ContactsModel` : gestion de la liste des contacts, chargement, recherche, pagination et opérations CRUD.
- `LocaleModel` : gestion de la langue sélectionnée.

L'utilisation de `ChangeNotifier` permet d'informer automatiquement les composants concernés lorsqu'un état change.

## 7. Authentification et sécurité

Le mode distant utilise un mécanisme d'authentification basé sur JWT.

Le jeton est conservé avec `Flutter Secure Storage`.

L'application prévoit notamment :

- La validation des données saisies.
- La gestion des erreurs d'authentification.
- La gestion des sessions expirées.
- La transmission du jeton dans les requêtes protégées.
- La suppression locale du jeton lors de la déconnexion.

La validation côté mobile améliore l'expérience utilisateur, mais les contrôles de sécurité et la validation définitive des données doivent également être assurés par le backend.

## 8. Internationalisation

Les traductions sont stockées dans des fichiers ARB :

- `app_fr.arb` : traductions françaises.
- `app_ar.arb` : traductions arabes.

La génération des fichiers de localisation est configurée dans `l10n.yaml`.

Flutter utilise ensuite les classes générées pour afficher les textes correspondant à la langue active.

## 9. Configuration du projet

### Prérequis

- Flutter SDK compatible avec les contraintes du projet.
- Dart SDK compatible avec Flutter.
- Android Studio ou Visual Studio Code.
- Un émulateur ou un appareil compatible.
- Un serveur FastAPI accessible pour le mode distant.

### Installation

Récupérer le projet :

```bash
git clone <URL_DU_DEPOT>
cd repertoire_app/mobile
```

Installer les dépendances :

```bash
flutter pub get
```

### Choix du mode de stockage

Le projet utilise la variable d'environnement `REPOSITORY`.

Mode SQLite :

```bash
flutter run --dart-define=REPOSITORY=sqlite
```

Mode API REST :

```bash
flutter run --dart-define=REPOSITORY=rest --dart-define=API_URL=http://10.0.2.2:8000
```

**Remarque :** `10.0.2.2` correspond généralement à l'adresse permettant à un émulateur Android d'accéder au serveur exécuté sur la machine hôte. Pour un appareil physique, il faut utiliser une adresse réseau accessible depuis cet appareil.

## 10. Dépendances principales

Les dépendances du projet sont déclarées dans `pubspec.yaml`.

- `provider` : gestion de l'état.
- `http` : communication HTTP.
- `sqflite` : base de données SQLite.
- `flutter_secure_storage` : stockage sécurisé.
- `path` : gestion des chemins.
- `flutter_localizations` : prise en charge des langues.
- `intl` : gestion des formats et des pluriels.

## 11. Qualité du code

Le projet utilise `flutter_lints` pour appliquer des règles d'analyse statique du code Dart.

La configuration est définie dans :

```text
analysis_options.yaml
```

Elle permet de favoriser la lisibilité, la cohérence et le respect des bonnes pratiques de développement Flutter.

---

## 12. Auteur

Projet académique développé dans le cadre d'un travail de développement mobile.

**Nom du projet :** Peopleo  
**Technologies principales :** Flutter et Dart

---

*Peopleo – Simplifier la gestion des contacts.*
