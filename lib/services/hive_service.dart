import 'package:hive_flutter/hive_flutter.dart';
import 'package:student_manager/models/user_hive_model.dart';
import 'package:student_manager/models/appointment_hive_model.dart';

/// Hive Service - Initialize Hive and manage boxes
class HiveService {
  static const String usersBoxName = 'users';
  static const String appointmentsBoxName = 'appointments';

  /// Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(UserHiveModelAdapter());
    Hive.registerAdapter(AppointmentHiveModelAdapter());
    
    // Open boxes
    await Hive.openBox<UserHiveModel>(usersBoxName);
    await Hive.openBox<AppointmentHiveModel>(appointmentsBoxName);
  }

  /// Get users box
  static Box<UserHiveModel> get usersBox => Hive.box<UserHiveModel>(usersBoxName);

  /// Get appointments box
  static Box<AppointmentHiveModel> get appointmentsBox => Hive.box<AppointmentHiveModel>(appointmentsBoxName);
}

