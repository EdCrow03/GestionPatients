import 'package:flutter/material.dart';
import 'package:student_manager/models/user_hive_model.dart';
import 'package:student_manager/models/appointment_hive_model.dart';
import 'package:student_manager/services/user_service.dart';
import 'package:intl/intl.dart';

/// Appointment Details Page - View detailed information about an appointment
class AppointmentDetailsPage extends StatelessWidget {
  final AppointmentHiveModel appointment;
  final UserHiveModel client;
  final bool isReadOnly;

  const AppointmentDetailsPage({
    super.key,
    required this.appointment,
    required this.client,
    this.isReadOnly = true,
  });

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }

  String _formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final admin = UserService().getUserById(appointment.createdBy);
    final adminName = admin?.fullName ?? 'Unknown';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointment Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: appointment.confirmed
                      ? [Colors.green.shade400, Colors.green.shade600]
                      : [Colors.orange.shade400, Colors.orange.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (appointment.confirmed ? Colors.green : Colors.orange).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      appointment.confirmed ? Icons.check_circle : Icons.schedule,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          appointment.confirmed ? 'Confirmed' : 'Pending',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Details Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildDetailRow(
                      context,
                      icon: Icons.person_outline,
                      label: 'Client',
                      value: client.fullName,
                      color: colorScheme.primary,
                    ),
                    const Divider(height: 32),
                    _buildDetailRow(
                      context,
                      icon: Icons.calendar_today_outlined,
                      label: 'Appointment Date',
                      value: _formatDate(appointment.appointmentDate),
                      color: colorScheme.primary,
                    ),
                    const Divider(height: 32),
                    _buildDetailRow(
                      context,
                      icon: Icons.description_outlined,
                      label: 'Service Description',
                      value: appointment.serviceDescription,
                      color: colorScheme.primary,
                      isMultiline: true,
                    ),
                    const Divider(height: 32),
                    _buildDetailRow(
                      context,
                      icon: Icons.admin_panel_settings_outlined,
                      label: 'Created By',
                      value: adminName,
                      color: colorScheme.primary,
                    ),
                    const Divider(height: 32),
                    _buildDetailRow(
                      context,
                      icon: Icons.access_time_outlined,
                      label: 'Created At',
                      value: _formatDateTime(appointment.createdAt),
                      color: colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isMultiline = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
