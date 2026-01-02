import 'package:hive/hive.dart';

part 'appointment_hive_model.g.dart';

/// Appointment Hive model - User HAS MANY Appointments (relational via userId)
@HiveType(typeId: 1)
class AppointmentHiveModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  int userId; // Foreign key → User.id (the client)

  @HiveField(2)
  int createdBy; // Admin User.id (who created this appointment)

  @HiveField(3)
  DateTime appointmentDate;

  @HiveField(4)
  String serviceDescription;

  @HiveField(5)
  bool confirmed;

  @HiveField(6)
  DateTime createdAt;

  AppointmentHiveModel({
    required this.id,
    required this.userId,
    required this.createdBy,
    required this.appointmentDate,
    required this.serviceDescription,
    required this.confirmed,
    required this.createdAt,
  });

  /// Create a copy with updated fields
  AppointmentHiveModel copyWith({
    int? id,
    int? userId,
    int? createdBy,
    DateTime? appointmentDate,
    String? serviceDescription,
    bool? confirmed,
    DateTime? createdAt,
  }) {
    return AppointmentHiveModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      createdBy: createdBy ?? this.createdBy,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      confirmed: confirmed ?? this.confirmed,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

