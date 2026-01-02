import 'package:student_manager/models/appointment_hive_model.dart';
import 'package:student_manager/services/hive_service.dart';

/// Appointment Service - CRUD operations for appointments using Hive
/// Implements User HAS MANY Appointments relationship
class AppointmentService {
  /// Get all appointments for a specific user (User HAS MANY Appointments)
  List<AppointmentHiveModel> getAppointmentsByUser(int userId) {
    final appointments = HiveService.appointmentsBox.values.toList();
    final userAppointments = appointments.where((a) => a.userId == userId).toList();
    
    // Sort by appointmentDate in descending order (most recent first)
    userAppointments.sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));
    
    return userAppointments;
  }

  /// Get all appointments (for admins)
  List<AppointmentHiveModel> getAllAppointments({
    DateTime? startDate,
    DateTime? endDate,
    bool? confirmed,
  }) {
    var appointments = HiveService.appointmentsBox.values.toList();

    // Apply filters
    if (startDate != null) {
      appointments = appointments.where((a) => a.appointmentDate.isAfter(startDate) || 
                                      a.appointmentDate.isAtSameMomentAs(startDate)).toList();
    }
    if (endDate != null) {
      appointments = appointments.where((a) => a.appointmentDate.isBefore(endDate) || 
                                      a.appointmentDate.isAtSameMomentAs(endDate)).toList();
    }
    if (confirmed != null) {
      appointments = appointments.where((a) => a.confirmed == confirmed).toList();
    }

    // Sort by appointmentDate in descending order
    appointments.sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));

    return appointments;
  }

  /// Get appointment by ID
  AppointmentHiveModel? getAppointmentById(int appointmentId) {
    return HiveService.appointmentsBox.get(appointmentId);
  }

  /// Add a new appointment
  Future<int> addAppointment(AppointmentHiveModel appointment) async {
    // Generate new ID if not set
    if (appointment.id == 0) {
      final existingAppointments = HiveService.appointmentsBox.values.toList();
      final maxId = existingAppointments.isEmpty
          ? 0
          : existingAppointments.map((a) => a.id).reduce((a, b) => a > b ? a : b);
      appointment.id = maxId + 1;
    }
    
    await HiveService.appointmentsBox.put(appointment.id, appointment);
    return appointment.id;
  }

  /// Update appointment
  Future<void> updateAppointment(AppointmentHiveModel appointment) async {
    await HiveService.appointmentsBox.put(appointment.id, appointment);
  }

  /// Delete appointment
  Future<void> deleteAppointment(int appointmentId) async {
    await HiveService.appointmentsBox.delete(appointmentId);
  }

  /// Get next available appointment ID
  int getNextAppointmentId() {
    final existingAppointments = HiveService.appointmentsBox.values.toList();
    if (existingAppointments.isEmpty) return 1;
    final maxId = existingAppointments.map((a) => a.id).reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }
}

