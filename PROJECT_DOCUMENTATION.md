# 📚 Documentation Complète du Projet - Système de Gestion des Absences

## 📋 Table des Matières

1. [Vue d'Ensemble du Projet](#vue-densemble-du-projet)
2. [Architecture Technique](#architecture-technique)
3. [Modèles de Données](#modèles-de-données)
4. [Services et Couche Métier](#services-et-couche-métier)
5. [Interface Utilisateur](#interface-utilisateur)
6. [Authentification et Autorisation](#authentification-et-autorisation)
7. [Gestion des Données](#gestion-des-données)
8. [Flux de Navigation](#flux-de-navigation)
9. [Installation et Configuration](#installation-et-configuration)
10. [Structure du Code](#structure-du-code)
11. [Relations et Intégrité des Données](#relations-et-intégrité-des-données)
12. [Fonctionnalités Détaillées](#fonctionnalités-détaillées)
13. [Bonnes Pratiques et Design Patterns](#bonnes-pratiques-et-design-patterns)
14. [Technologies Utilisées](#technologies-utilisées)

---

## 🎯 Vue d'Ensemble du Projet

### Description
Le **Système de Gestion des Absences** est une application Flutter développée pour gérer efficacement les absences des étudiants dans un établissement éducatif. L'application utilise **Hive** comme base de données locale, offrant une solution performante et offline-first.

### Objectifs Principaux
- ✅ Gestion centralisée des absences étudiantes
- ✅ Séparation claire des rôles (Admin vs Étudiant)
- ✅ Interface intuitive et responsive
- ✅ Stockage local avec Hive (pas de dépendance cloud)
- ✅ Architecture modulaire et maintenable

### Public Cible
- **Administrateurs/Managers** : Gestion complète des étudiants et absences
- **Étudiants** : Consultation de leurs propres absences (lecture seule)

---

## 🏗️ Architecture Technique

### Architecture Globale
Le projet suit une **architecture en couches** (Layered Architecture) avec séparation claire des responsabilités :

```
┌─────────────────────────────────────┐
│         UI Layer (Pages)            │
│  - Widgets et Interface Utilisateur │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      Service Layer                  │
│  - UserService, AbsenceService      │
│  - AuthService, HiveService         │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      Data Layer (Hive)              │
│  - UserHiveModel, AbsenceHiveModel  │
│  - Hive Boxes (Storage)             │
└─────────────────────────────────────┘
```

### Principes Architecturaux

1. **Séparation des Préoccupations (SoC)**
   - Chaque couche a une responsabilité unique
   - Pas de logique métier dans l'UI
   - Services indépendants de l'interface

2. **Single Responsibility Principle (SRP)**
   - Chaque service gère un domaine spécifique
   - Modèles de données dédiés

3. **Dependency Inversion**
   - L'UI dépend des services abstraits
   - Services dépendent des modèles, pas de l'implémentation

4. **Clean Architecture**
   - Code organisé par fonctionnalité
   - Réutilisabilité maximale

---

## 📊 Modèles de Données

### 1. UserHiveModel

**Type Hive** : `typeId: 0`

Représente un utilisateur du système (Admin ou Étudiant).

#### Structure
```dart
@HiveType(typeId: 0)
class UserHiveModel extends HiveObject {
  @HiveField(0) int id;              // Clé primaire (auto-générée)
  @HiveField(1) String email;        // Email unique
  @HiveField(2) String password;     // Mot de passe (non hashé - à améliorer)
  @HiveField(3) String nom;          // Nom de famille
  @HiveField(4) String prenom;       // Prénom
  @HiveField(5) String role;          // "admin" | "student"
}
```

#### Propriétés Calculées
- `isAdmin` → `bool` : Vérifie si l'utilisateur est admin
- `isStudent` → `bool` : Vérifie si l'utilisateur est étudiant
- `fullName` → `String` : Retourne "prenom nom"

#### Méthodes
- `copyWith(...)` : Crée une copie avec des champs modifiés

#### Contraintes
- `id` : Entier positif, auto-généré
- `email` : Format email valide, unique
- `password` : Minimum 6 caractères
- `role` : Doit être "admin" ou "student"

---

### 2. AbsenceHiveModel

**Type Hive** : `typeId: 1`

Représente une absence enregistrée pour un étudiant.

#### Structure
```dart
@HiveType(typeId: 1)
class AbsenceHiveModel extends HiveObject {
  @HiveField(0) int id;              // Clé primaire
  @HiveField(1) int userId;          // FK → User.id (étudiant absent)
  @HiveField(2) int addedBy;         // FK → User.id (admin qui a créé)
  @HiveField(3) DateTime dateAbsence; // Date de l'absence
  @HiveField(4) String reason;       // Raison de l'absence
  @HiveField(5) bool justified;      // Statut de justification
  @HiveField(6) DateTime createdAt;  // Date de création
}
```

#### Relations
- **User HAS MANY Absences** : Relation 1-N via `userId`
- **Admin creates Absence** : Relation via `addedBy`

#### Méthodes
- `copyWith(...)` : Crée une copie avec des champs modifiés

#### Contraintes
- `id` : Entier positif, auto-généré
- `userId` : Doit référencer un User existant avec role="student"
- `addedBy` : Doit référencer un User existant avec role="admin"
- `dateAbsence` : Date valide
- `reason` : Non vide

---

## 🔧 Services et Couche Métier

### 1. HiveService

**Responsabilité** : Initialisation et gestion des boxes Hive

#### Méthodes Statiques
```dart
static Future<void> init()
  // Initialise Hive, enregistre les adapters, ouvre les boxes

static Box<UserHiveModel> get usersBox
  // Retourne la box des utilisateurs

static Box<AbsenceHiveModel> get absencesBox
  // Retourne la box des absences
```

#### Boxes Hive
- **users** : Stocke tous les utilisateurs (admins + étudiants)
- **absences** : Stocke toutes les absences

#### Cycle de Vie
- Initialisation au démarrage de l'app (`main.dart`)
- Boxes ouvertes une seule fois
- Adapters enregistrés avant l'ouverture des boxes

---

### 2. UserService

**Responsabilité** : CRUD complet pour les utilisateurs

#### Méthodes Principales

##### Lecture
```dart
List<UserHiveModel> getAllUsers({String? role})
  // Récupère tous les utilisateurs, optionnellement filtrés par rôle

List<UserHiveModel> getStudents()
  // Récupère uniquement les étudiants (role="student")

UserHiveModel? getUserById(int userId)
  // Récupère un utilisateur par ID (O(1) avec Hive)

UserHiveModel? getUserByEmail(String email)
  // Récupère un utilisateur par email (O(n))

UserHiveModel? login(String email, String password)
  // Authentifie un utilisateur
```

##### Écriture
```dart
Future<int> addUser(UserHiveModel user)
  // Ajoute un utilisateur, génère l'ID si nécessaire

Future<void> updateUser(UserHiveModel user)
  // Met à jour un utilisateur existant

Future<void> deleteUser(int userId)
  // Supprime un utilisateur
```

##### Utilitaires
```dart
int getNextUserId()
  // Génère le prochain ID disponible
```

#### Gestion des IDs
- Auto-génération si `id == 0`
- Calcul du max ID existant + 1
- Thread-safe (Hive gère la concurrence)

---

### 3. AbsenceService

**Responsabilité** : CRUD complet pour les absences

#### Méthodes Principales

##### Lecture
```dart
List<AbsenceHiveModel> getAbsencesByUser(int userId)
  // Récupère toutes les absences d'un étudiant
  // Triées par date décroissante

List<AbsenceHiveModel> getAllAbsences({
    DateTime? startDate,
    DateTime? endDate,
    bool? justified,
  })
  // Récupère toutes les absences avec filtres optionnels
  // Pour les admins uniquement

AbsenceHiveModel? getAbsenceById(int absenceId)
  // Récupère une absence par ID
```

##### Écriture
```dart
Future<int> addAbsence(AbsenceHiveModel absence)
  // Ajoute une absence, génère l'ID si nécessaire

Future<void> updateAbsence(AbsenceHiveModel absence)
  // Met à jour une absence

Future<void> deleteAbsence(int absenceId)
  // Supprime une absence
```

##### Utilitaires
```dart
int getNextAbsenceId()
  // Génère le prochain ID disponible
```

#### Filtrage
- **Par date** : `startDate` et `endDate` (inclusif)
- **Par justification** : `justified` (true/false)
- **Tri** : Toujours par `dateAbsence` décroissante

---

### 4. AuthService

**Responsabilité** : Authentification des utilisateurs

#### Méthodes
```dart
UserHiveModel? login(String email, String password)
  // Authentifie un utilisateur
  // Retourne null si credentials invalides

UserHiveModel? getUserById(int userId)
  // Récupère un utilisateur par ID (délégation à UserService)
```

#### Sécurité
- ⚠️ **Note** : Les mots de passe sont stockés en clair
- 🔒 **Amélioration recommandée** : Hash avec bcrypt ou similar

---

## 🖥️ Interface Utilisateur

### Structure des Pages

```
lib/
├── Auth/
│   └── LoginPage.dart          # Page de connexion
├── Pages/
│   ├── manager_dashboard.dart   # Dashboard admin
│   ├── student_dashboard.dart   # Dashboard étudiant
│   ├── student_list_page.dart   # Liste des étudiants (CRUD)
│   ├── add_student_page.dart    # Ajouter un étudiant
│   ├── edit_student_page.dart   # Modifier un étudiant
│   ├── student_absences_page.dart # Absences d'un étudiant
│   ├── absence_list_page.dart   # Toutes les absences (avec filtres)
│   ├── add_absence_page.dart   # Ajouter une absence
│   ├── edit_absence_page.dart   # Modifier une absence
│   ├── absence_details_page.dart # Détails d'une absence
│   ├── my_absences_page.dart    # Mes absences (étudiant)
│   └── init_manager_page.dart   # Création du premier admin
```

---

### 1. LoginPage

**Route** : `/` (page d'accueil)

#### Fonctionnalités
- Formulaire de connexion (email + password)
- Validation des champs
- Gestion des erreurs
- Redirection basée sur le rôle
- Bouton "Créer Manager" si aucun admin n'existe

#### Flux
```
User Input → Validation → AuthService.login() → Navigation
                                         ↓
                              ┌──────────┴──────────┐
                              │                     │
                        isAdmin?              isStudent?
                              │                     │
                              ▼                     ▼
                    ManagerDashboard      StudentDashboard
```

#### États
- `_isLoading` : Indicateur de chargement
- `_hasAdmin` : Existence d'un compte admin
- `_message` : Messages d'erreur/succès

---

### 2. ManagerDashboard

**Accès** : Admin uniquement

#### Fonctionnalités
- Affichage du nom de l'admin
- Navigation vers :
  - Liste des étudiants
  - Liste de toutes les absences
- Menu de déconnexion

#### Widgets Principaux
- `_buildActionCard()` : Cartes d'action cliquables

---

### 3. StudentDashboard

**Accès** : Étudiant uniquement

#### Fonctionnalités
- Affichage du nom de l'étudiant
- Navigation vers "Mes absences"
- Menu de déconnexion

#### Restrictions
- Pas d'accès aux autres étudiants
- Pas de création/modification d'absences

---

### 4. StudentListPage

**Accès** : Admin uniquement

#### Fonctionnalités
- Liste de tous les étudiants
- Actions par étudiant :
  - 👁️ Voir les absences
  - ✏️ Modifier
  - 🗑️ Supprimer
- Bouton "➕" pour ajouter un étudiant

#### Réactivité
- `ValueListenableBuilder` sur la box Hive
- Mise à jour automatique lors des changements

#### Confirmation de Suppression
- Dialog de confirmation avant suppression
- Snackbar de succès/erreur

---

### 5. AddStudentPage / EditStudentPage

**Accès** : Admin uniquement

#### Champs du Formulaire
- Email (validation format)
- Mot de passe (min 6 caractères)
- Nom
- Prénom

#### Validation
- Champs obligatoires
- Format email valide
- Longueur minimale du mot de passe

#### Actions
- `AddStudentPage` : Crée un nouvel étudiant
- `EditStudentPage` : Met à jour un étudiant existant
  - Mot de passe optionnel (vide = pas de changement)

---

### 6. AbsenceListPage

**Accès** : Admin uniquement

#### Fonctionnalités
- Liste de toutes les absences
- Filtres :
  - 📅 Date de début
  - 📅 Date de fin
  - ✅ Justifiées / ❌ Non justifiées
- Chips de filtres actifs (supprimables)
- Bouton "➕ Add Absence" (FAB)

#### Affichage
- Nom de l'étudiant
- Date de l'absence
- Raison
- Statut (justifiée/non justifiée)
- Icône colorée selon le statut

#### Filtrage
- Dialog modal pour sélectionner les filtres
- Application en temps réel
- Réinitialisation possible

---

### 7. AddAbsencePage

**Accès** : Admin uniquement

#### Fonctionnalités
- Sélection d'un étudiant (dropdown)
- Sélection de la date (date picker)
- Saisie de la raison (textarea)
- Checkbox "Justifiée"

#### Comportement
- Si `student` est fourni en paramètre, pré-sélectionné
- Sinon, dropdown avec tous les étudiants
- Validation : tous les champs requis

#### Gestion du Dropdown
- Résolution des doublons par ID
- Validation que l'étudiant sélectionné existe dans la liste

---

### 8. EditAbsencePage

**Accès** : Admin uniquement

#### Fonctionnalités
- Modification de :
  - Date d'absence
  - Raison
  - Statut justifiée
- Pré-remplissage avec les valeurs actuelles

---

### 9. AbsenceDetailsPage

**Accès** : Admin et Étudiant (lecture seule pour étudiants)

#### Informations Affichées
- Étudiant concerné
- Date d'absence
- Raison
- Statut (justifiée/non justifiée)
- Enregistrée par (nom de l'admin)
- Date de création

#### Affichage
- Card avec ListTiles
- Icônes colorées
- Formatage des dates

---

### 10. StudentAbsencesPage

**Accès** : Admin uniquement

#### Fonctionnalités
- Liste des absences d'un étudiant spécifique
- Actions par absence :
  - ✏️ Modifier
  - 🗑️ Supprimer
  - 👁️ Voir détails
- Bouton "➕" pour ajouter une absence (pré-sélection de l'étudiant)

---

### 11. MyAbsencesPage

**Accès** : Étudiant uniquement

#### Fonctionnalités
- Liste des absences de l'étudiant connecté
- Groupement par statut :
  - ❌ Absences non justifiées (rouge)
  - ✅ Absences justifiées (vert)
- Affichage en lecture seule
- Navigation vers les détails

#### Design
- Cards colorées selon le statut
- Tri par date décroissante
- Compteurs par catégorie

---

### 12. InitManagerPage

**Accès** : Public (si aucun admin n'existe)

#### Fonctionnalités
- Création du premier compte admin
- Vérification qu'aucun admin n'existe déjà
- Auto-login après création
- Redirection vers ManagerDashboard

#### Validation
- Tous les champs requis
- Format email valide
- Mot de passe min 6 caractères

---

## 🔐 Authentification et Autorisation

### Système d'Authentification

#### Processus de Connexion
1. Saisie email + password
2. Validation des champs
3. Appel `AuthService.login()`
4. Recherche par email
5. Vérification du mot de passe
6. Retour de `UserHiveModel` ou `null`

#### Redirection Post-Login
```dart
if (user.isAdmin) → ManagerDashboard
if (user.isStudent) → StudentDashboard
```

### Contrôle d'Accès (RBAC)

#### Rôle Admin
- ✅ Créer/Modifier/Supprimer des étudiants
- ✅ Créer/Modifier/Supprimer des absences
- ✅ Voir tous les étudiants
- ✅ Voir toutes les absences
- ✅ Filtrer les absences
- ✅ Accès à tous les dashboards

#### Rôle Étudiant
- ✅ Voir ses propres absences
- ✅ Voir les détails de ses absences
- ❌ Créer/Modifier/Supprimer des absences
- ❌ Voir d'autres étudiants
- ❌ Accès aux fonctionnalités admin

#### Implémentation
- Vérification `user.isAdmin` / `user.isStudent`
- Masquage conditionnel des boutons
- Navigation conditionnelle
- Validation côté service (à améliorer)

---

## 💾 Gestion des Données

### Hive - Base de Données Locale

#### Avantages
- ✅ Performance élevée
- ✅ Offline-first
- ✅ Pas de dépendance cloud
- ✅ Type-safe avec adapters
- ✅ Réactivité avec ValueListenableBuilder

#### Structure de Stockage
```
Hive/
├── users.hive          # Box des utilisateurs
└── absences.hive       # Box des absences
```

#### Adapters Hive
- `UserHiveModelAdapter` (typeId: 0)
- `AbsenceHiveModelAdapter` (typeId: 1)

#### Gestion des IDs
- Auto-génération séquentielle
- Calcul du max ID + 1
- Pas de collision possible

### Relations de Données

#### User HAS MANY Absences
```
User (1) ──────< (N) Absence
  id              userId (FK)
```

#### Admin creates Absence
```
User (admin) ────< (N) Absence
  id              addedBy (FK)
```

#### Implémentation
- Relations via IDs (pas d'objets imbriqués)
- Jointures manuelles dans les services
- Pas de contraintes de clé étrangère (Hive ne les supporte pas)

### Intégrité des Données

#### Contraintes Implémentées
- ✅ IDs uniques (gérés par Hive)
- ✅ Validation des formats (email, dates)
- ✅ Champs requis

#### Contraintes Manquantes (à améliorer)
- ⚠️ Pas de vérification d'existence des FK
- ⚠️ Pas de cascade delete
- ⚠️ Pas de validation de cohérence

---

## 🧭 Flux de Navigation

### Diagramme de Navigation

```
                    LoginPage
                         │
        ┌────────────────┼────────────────┐
        │                                  │
   isAdmin?                          isStudent?
        │                                  │
        ▼                                  ▼
ManagerDashboard                  StudentDashboard
        │                                  │
   ┌────┴────┐                            │
   │         │                            │
   ▼         ▼                            ▼
StudentList  AbsenceList          MyAbsencesPage
   │         │                            │
   │         │                            │
   ▼         ▼                            ▼
AddStudent  AddAbsence            AbsenceDetails
EditStudent EditAbsence
StudentAbsences
```

### Routes Principales

| Route | Page | Accès |
|-------|------|-------|
| `/` | LoginPage | Public |
| `/manager-dashboard` | ManagerDashboard | Admin |
| `/student-dashboard` | StudentDashboard | Étudiant |
| `/students` | StudentListPage | Admin |
| `/students/add` | AddStudentPage | Admin |
| `/students/edit` | EditStudentPage | Admin |
| `/absences` | AbsenceListPage | Admin |
| `/absences/add` | AddAbsencePage | Admin |
| `/absences/edit` | EditAbsencePage | Admin |
| `/absences/details` | AbsenceDetailsPage | Admin/Étudiant |
| `/my-absences` | MyAbsencesPage | Étudiant |
| `/init-manager` | InitManagerPage | Public (si pas d'admin) |

---

## 🚀 Installation et Configuration

### Prérequis
- Flutter SDK >= 3.3.4
- Dart SDK compatible
- IDE (VS Code / Android Studio)

### Installation

#### 1. Cloner le Projet
```bash
git clone <repository-url>
cd gestion_etudiant-main
```

#### 2. Installer les Dépendances
```bash
flutter pub get
```

#### 3. Vérifier la Configuration
```bash
flutter doctor
```

#### 4. Lancer l'Application
```bash
# Web
flutter run -d chrome

# Android
flutter run -d android

# iOS
flutter run -d ios
```

### Dépendances Principales

```yaml
dependencies:
  flutter:
    sdk: flutter
  hive: ^2.2.3              # Base de données locale
  hive_flutter: ^1.1.0      # Intégration Flutter
  intl: ^0.19.0              # Formatage (dates, etc.)
  cupertino_icons: ^1.0.6    # Icônes iOS
```

### Configuration Hive

L'initialisation se fait automatiquement dans `main.dart` :
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();  // Initialise Hive
  runApp(const MyApp());
}
```

### Première Utilisation

1. **Lancer l'application**
2. **Créer le premier compte admin** :
   - Si aucun admin n'existe, un bouton apparaît
   - Cliquer sur "Créer le compte Manager"
   - Remplir le formulaire
   - Connexion automatique

3. **Créer des étudiants** :
   - Se connecter en tant qu'admin
   - Aller dans "Gérer les étudiants"
   - Cliquer sur "➕" pour ajouter

4. **Enregistrer des absences** :
   - Aller dans "Voir toutes les absences"
   - Cliquer sur "➕ Add Absence"
   - Sélectionner un étudiant, date, raison, statut

---

## 📁 Structure du Code

### Organisation des Fichiers

```
lib/
├── main.dart                    # Point d'entrée
├── Auth/
│   └── LoginPage.dart           # Authentification
├── models/
│   ├── user_hive_model.dart    # Modèle User
│   ├── user_hive_model.g.dart  # Adapter généré
│   ├── absence_hive_model.dart # Modèle Absence
│   └── absence_hive_model.g.dart # Adapter généré
├── services/
│   ├── hive_service.dart        # Initialisation Hive
│   ├── user_service.dart        # CRUD Users
│   ├── absence_service.dart     # CRUD Absences
│   └── auth_service.dart        # Authentification
└── Pages/
    ├── manager_dashboard.dart   # Dashboard admin
    ├── student_dashboard.dart   # Dashboard étudiant
    ├── student_list_page.dart   # Liste étudiants
    ├── add_student_page.dart    # Ajouter étudiant
    ├── edit_student_page.dart   # Modifier étudiant
    ├── student_absences_page.dart # Absences d'un étudiant
    ├── absence_list_page.dart  # Toutes les absences
    ├── add_absence_page.dart   # Ajouter absence
    ├── edit_absence_page.dart  # Modifier absence
    ├── absence_details_page.dart # Détails absence
    ├── my_absences_page.dart   # Mes absences (étudiant)
    └── init_manager_page.dart  # Création premier admin
```

### Conventions de Nommage

- **Fichiers** : `snake_case.dart`
- **Classes** : `PascalCase`
- **Variables/Méthodes** : `camelCase`
- **Constantes** : `UPPER_SNAKE_CASE`
- **Services** : `*Service`
- **Modèles** : `*HiveModel`
- **Pages** : `*Page`

---

## 🔗 Relations et Intégrité des Données

### Modèle Relationnel

#### Entité User
```
User {
  id: PK (int)
  email: UNIQUE (String)
  password: (String)
  nom: (String)
  prenom: (String)
  role: ENUM("admin", "student")
}
```

#### Entité Absence
```
Absence {
  id: PK (int)
  userId: FK → User.id (int)
  addedBy: FK → User.id (int)
  dateAbsence: (DateTime)
  reason: (String)
  justified: (bool)
  createdAt: (DateTime)
}
```

### Contraintes de Relations

#### User HAS MANY Absences
- Un User peut avoir 0..N Absences
- Une Absence appartient à exactement 1 User
- Relation via `userId`

#### Admin creates Absence
- Un Admin peut créer 0..N Absences
- Une Absence est créée par exactement 1 Admin
- Relation via `addedBy`

### Règles Métier

1. **Création d'Absence** :
   - `userId` doit référencer un User avec `role="student"`
   - `addedBy` doit référencer un User avec `role="admin"`

2. **Suppression d'User** :
   - ⚠️ Pas de cascade delete implémentée
   - Les absences orphelines peuvent exister

3. **Modification d'User** :
   - Changement de rôle possible
   - ⚠️ Pas de validation si un admin devient étudiant avec des absences créées

---

## ⚙️ Fonctionnalités Détaillées

### 1. Gestion des Étudiants (Admin)

#### Création
- Formulaire avec validation
- Génération automatique de l'ID
- Vérification d'unicité de l'email (à améliorer)

#### Modification
- Pré-remplissage des champs
- Mot de passe optionnel (vide = pas de changement)
- Validation des champs

#### Suppression
- Confirmation requise
- ⚠️ Pas de vérification des absences liées

#### Consultation
- Liste avec recherche (à implémenter)
- Tri (à implémenter)
- Pagination (à implémenter)

### 2. Gestion des Absences (Admin)

#### Création
- Sélection d'étudiant (dropdown)
- Sélection de date (date picker)
- Saisie de raison (textarea)
- Toggle justifiée/non justifiée

#### Modification
- Modification de tous les champs sauf étudiant
- Validation des champs

#### Suppression
- Confirmation requise
- Suppression définitive

#### Filtrage
- Par date (début/fin)
- Par statut (justifiée/non justifiée)
- Combinaison de filtres
- Réinitialisation

#### Consultation
- Liste avec toutes les absences
- Affichage du nom de l'étudiant
- Tri par date décroissante
- Groupement (à implémenter)

### 3. Consultation des Absences (Étudiant)

#### Affichage
- Uniquement les absences de l'étudiant connecté
- Groupement par statut (justifiée/non justifiée)
- Tri par date décroissante
- Compteurs par catégorie

#### Détails
- Toutes les informations de l'absence
- Nom de l'admin qui a créé
- Date de création
- Lecture seule

### 4. Authentification

#### Connexion
- Validation email/password
- Gestion des erreurs
- Redirection basée sur le rôle

#### Sécurité
- ⚠️ Mots de passe en clair (à améliorer)
- Pas de session timeout
- Pas de "Remember me"

---

## 🎨 Bonnes Pratiques et Design Patterns

### Patterns Utilisés

#### 1. Service Layer Pattern
- Abstraction de la logique métier
- Réutilisabilité
- Testabilité

#### 2. Repository Pattern (implicite)
- UserService et AbsenceService agissent comme repositories
- Abstraction de la source de données

#### 3. ValueListenableBuilder Pattern
- Réactivité avec Hive
- Mise à jour automatique de l'UI

#### 4. Factory Pattern
- `copyWith()` dans les modèles
- Création d'instances modifiées

### Bonnes Pratiques Implémentées

✅ **Séparation des responsabilités**
✅ **Nommage cohérent**
✅ **Validation des entrées**
✅ **Gestion d'erreurs basique**
✅ **Code modulaire**
✅ **Commentaires sur la logique complexe**

### Améliorations Recommandées

⚠️ **Sécurité** :
- Hash des mots de passe (bcrypt)
- Validation des FK
- Cascade delete

⚠️ **Performance** :
- Indexation des recherches
- Pagination pour grandes listes
- Cache des données fréquentes

⚠️ **UX** :
- Recherche dans les listes
- Tri personnalisable
- Filtres avancés
- Export des données

⚠️ **Architecture** :
- State management (Provider/Riverpod)
- Gestion d'état globale
- Navigation avec go_router

⚠️ **Tests** :
- Unit tests pour les services
- Widget tests pour les pages
- Integration tests

---

## 🛠️ Technologies Utilisées

### Framework
- **Flutter** : Framework UI cross-platform
- **Dart** : Langage de programmation

### Base de Données
- **Hive** : Base de données NoSQL locale
- **Hive Flutter** : Intégration Flutter

### Packages
- **intl** : Formatage international (dates, nombres)

### Outils de Développement
- **Flutter SDK** : Outils de build et développement
- **Dart Analyzer** : Analyse statique du code

---

## 📊 Métriques et Statistiques

### Code
- **Pages** : 12
- **Services** : 4
- **Modèles** : 2
- **Lignes de code** : ~3000+ (estimation)

### Fonctionnalités
- **CRUD Complet** : Users, Absences
- **Authentification** : Login basique
- **RBAC** : 2 rôles (Admin, Étudiant)
- **Filtres** : Dates, Statut

---

## 🔮 Évolutions Futures

### Court Terme
- [ ] Hash des mots de passe
- [ ] Recherche dans les listes
- [ ] Export CSV/PDF
- [ ] Statistiques (graphiques)

### Moyen Terme
- [ ] Notifications push
- [ ] Synchronisation cloud (optionnelle)
- [ ] Multi-établissements
- [ ] API REST

### Long Terme
- [ ] Application mobile native
- [ ] Dashboard analytics avancé
- [ ] Intégration avec systèmes externes
- [ ] IA pour détection de patterns

---

## 📝 Notes Techniques

### Limitations Actuelles

1. **Sécurité** :
   - Mots de passe en clair
   - Pas de chiffrement des données sensibles

2. **Performance** :
   - Pas de pagination
   - Recherches linéaires (O(n))

3. **Fonctionnalités** :
   - Pas de recherche
   - Pas de tri personnalisable
   - Pas d'export

4. **Architecture** :
   - Pas de state management global
   - Navigation basique

### Points d'Attention

- ⚠️ Les adapters Hive doivent être régénérés si les modèles changent
- ⚠️ Les IDs sont séquentiels, pas UUID
- ⚠️ Pas de migration de schéma automatique
- ⚠️ Pas de backup automatique

---

## 📞 Support et Maintenance

### Structure pour le Développement

1. **Nouvelle Fonctionnalité** :
   - Créer le modèle si nécessaire
   - Créer/Modifier le service
   - Créer/Modifier la page
   - Tester manuellement

2. **Modification de Modèle** :
   - Modifier le modèle
   - Régénérer l'adapter (ou modifier manuellement)
   - Mettre à jour les services
   - Tester la migration

3. **Debug** :
   - Utiliser `flutter run` avec hot reload
   - Vérifier les logs Hive
   - Inspecter les boxes avec Hive Inspector

---

## 📚 Références

### Documentation Officielle
- [Flutter Documentation](https://flutter.dev/docs)
- [Hive Documentation](https://docs.hivedb.dev)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

### Ressources
- [Flutter Best Practices](https://flutter.dev/docs/development/ui/best-practices)
- [Clean Architecture in Flutter](https://resocoder.com/flutter-clean-architecture-tdd)

---

## ✅ Conclusion

Ce projet représente une **solution complète de gestion des absences** avec :
- ✅ Architecture modulaire et maintenable
- ✅ Séparation claire des rôles
- ✅ Interface utilisateur intuitive
- ✅ Base de données locale performante
- ✅ Code structuré et documenté

**Prêt pour la production** avec quelques améliorations de sécurité recommandées.

---

**Version du Document** : 1.0  
**Dernière Mise à Jour** : 2024  
**Auteur** : Équipe de Développement


