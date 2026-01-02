# Migration Firebase → Hive - Notes

## ✅ Migration Complétée

Le projet a été complètement migré de Firebase/Firestore vers Hive (base de données locale Flutter).

## 📦 Nouvelles Dépendances

- `hive: ^2.2.3`
- `hive_flutter: ^1.1.0`

## 🗄️ Structure de Données (HAVE Relationship)

### User (UserHiveModel)
- `id` (int) - Clé primaire
- `email` (String)
- `password` (String)
- `nom` (String)
- `prenom` (String)
- `role` (String) - "admin" | "student"

### Absence (AbsenceHiveModel)
- `id` (int) - Clé primaire
- `userId` (int) - Foreign key → User.id (User HAS MANY Absences)
- `addedBy` (int) - Admin User.id
- `dateAbsence` (DateTime)
- `reason` (String)
- `justified` (bool)
- `createdAt` (DateTime)

## 🚀 Première Utilisation

1. Exécutez `flutter pub get` pour installer les dépendances
2. Lancez l'application
3. Si aucun admin n'existe, un bouton "Créer le compte Manager" apparaîtra
4. Créez le premier compte admin
5. Connectez-vous avec ce compte

## 📝 Notes Importantes

- Les données sont maintenant stockées localement (Hive)
- Pas besoin de configuration Firebase
- Les adapters Hive sont générés manuellement
- La relation HAS MANY est implémentée via `userId` (int)

