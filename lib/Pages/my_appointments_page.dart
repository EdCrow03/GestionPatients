import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:student_manager/models/user_hive_model.dart';
import 'package:student_manager/models/appointment_hive_model.dart';
import 'package:student_manager/services/appointment_service.dart';
import 'package:student_manager/services/hive_service.dart';
import 'package:student_manager/Pages/appointment_details_page.dart';
import 'package:intl/intl.dart';

/// My Appointments Page - Staff can view their own appointments (read-only)
class MyAppointmentsPage extends StatelessWidget {
  final UserHiveModel staff;
  final AppointmentService _appointmentService = AppointmentService();

  MyAppointmentsPage({super.key, required this.staff});

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
      ),
      body: ValueListenableBuilder(
        valueListenable: HiveService.appointmentsBox.listenable(),
        builder: (context, box, _) {
          final appointments = _appointmentService.getAppointmentsByUser(staff.id);

          if (appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 80,
                    color: colorScheme.onSurfaceVariant.withOpacity(0.5),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No appointments scheduled',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your appointments will appear here',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }

          final confirmedAppointments = appointments.where((a) => a.confirmed).toList();
          final unconfirmedAppointments = appointments.where((a) => !a.confirmed).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Total',
                      count: appointments.length,
                      color: colorScheme.primary,
                      icon: Icons.event_busy_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Confirmed',
                      count: confirmedAppointments.length,
                      color: Colors.green,
                      icon: Icons.check_circle_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Pending',
                      count: unconfirmedAppointments.length,
                      color: Colors.orange,
                      icon: Icons.schedule_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Unconfirmed Appointments Section
              if (unconfirmedAppointments.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, color: Colors.orange, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Pending Appointments (${unconfirmedAppointments.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...unconfirmedAppointments.map((appointment) {
                  return _buildAppointmentCard(context, appointment, false);
                }),
                const SizedBox(height: 24),
              ],
              // Confirmed Appointments Section
              if (confirmedAppointments.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: Colors.green, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Confirmed Appointments (${confirmedAppointments.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...confirmedAppointments.map((appointment) {
                  return _buildAppointmentCard(context, appointment, true);
                }),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(BuildContext context, AppointmentHiveModel appointment, bool isConfirmed) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cardColor = isConfirmed ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: cardColor.withOpacity(0.05),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AppointmentDetailsPage(
                appointment: appointment,
                client: staff,
                isReadOnly: true,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isConfirmed ? Icons.check_circle : Icons.schedule,
                  color: cardColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(appointment.appointmentDate),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      appointment.serviceDescription,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isConfirmed ? 'Confirmed' : 'Pending',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cardColor.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant.withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
