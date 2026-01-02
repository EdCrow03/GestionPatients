import 'package:hive/hive.dart';

part 'user_hive_model.g.dart';

/// User Hive model - User HAS MANY Absences
@HiveType(typeId: 0)
class UserHiveModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String email;

  @HiveField(2)
  String password;

  @HiveField(3)
  String nom;

  @HiveField(4)
  String prenom;

  @HiveField(5)
  String role; // "admin" | "staff"

  UserHiveModel({
    required this.id,
    required this.email,
    required this.password,
    required this.nom,
    required this.prenom,
    required this.role,
  });

  /// Check if user is an admin
  bool get isAdmin => role == 'admin';

  /// Check if user is staff
  bool get isStaff => role == 'staff';

  /// Full name getter
  String get fullName => '$prenom $nom';

  /// Create a copy with updated fields
  UserHiveModel copyWith({
    int? id,
    String? email,
    String? password,
    String? nom,
    String? prenom,
    String? role,
  }) {
    return UserHiveModel(
      id: id ?? this.id,
      email: email ?? this.email,
      password: password ?? this.password,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      role: role ?? this.role,
    );
  }
}

