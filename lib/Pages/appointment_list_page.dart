import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:student_manager/models/user_hive_model.dart';
import 'package:student_manager/models/appointment_hive_model.dart';
import 'package:student_manager/services/appointment_service.dart';
import 'package:student_manager/services/user_service.dart';
import 'package:student_manager/services/hive_service.dart';
import 'package:student_manager/Pages/appointment_details_page.dart';
import 'package:student_manager/Pages/add_appointment_page.dart';
import 'package:intl/intl.dart';

/// Appointment List Page - Admins can view all appointments with filters
class AppointmentListPage extends StatefulWidget {
  final UserHiveModel admin;

  const AppointmentListPage({super.key, required this.admin});

  @override
  _AppointmentListPageState createState() => _AppointmentListPageState();
}

class _AppointmentListPageState extends State<AppointmentListPage> {
  final AppointmentService _appointmentService = AppointmentService();
  final UserService _userService = UserService();
  DateTime? _startDate;
  DateTime? _endDate;
  bool? _confirmedFilter;

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Appointments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            tooltip: 'Filter',
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          if (_startDate != null || _endDate != null || _confirmedFilter != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceVariant.withOpacity(0.5),
                border: Border(
                  bottom: BorderSide(
                    color: colorScheme.outline.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_startDate != null)
                    Chip(
                      avatar: Icon(Icons.calendar_today, size: 16, color: colorScheme.primary),
                      label: Text('From: ${_formatDate(_startDate!)}'),
                      deleteIcon: Icon(Icons.close, size: 18, color: colorScheme.onSurfaceVariant),
                      onDeleted: () {
                        setState(() {
                          _startDate = null;
                        });
                      },
                      backgroundColor: colorScheme.primaryContainer,
                      labelStyle: TextStyle(color: colorScheme.onPrimaryContainer),
                    ),
                  if (_endDate != null)
                    Chip(
                      avatar: Icon(Icons.calendar_today, size: 16, color: colorScheme.primary),
                      label: Text('To: ${_formatDate(_endDate!)}'),
                      deleteIcon: Icon(Icons.close, size: 18, color: colorScheme.onSurfaceVariant),
                      onDeleted: () {
                        setState(() {
                          _endDate = null;
                        });
                      },
                      backgroundColor: colorScheme.primaryContainer,
                      labelStyle: TextStyle(color: colorScheme.onPrimaryContainer),
                    ),
                  if (_confirmedFilter != null)
                    Chip(
                      avatar: Icon(
                        _confirmedFilter! ? Icons.check_circle : Icons.cancel,
                        size: 16,
                        color: _confirmedFilter! ? Colors.green : Colors.orange,
                      ),
                      label: Text(_confirmedFilter! ? 'Confirmed' : 'Not Confirmed'),
                      deleteIcon: Icon(Icons.close, size: 18, color: colorScheme.onSurfaceVariant),
                      onDeleted: () {
                        setState(() {
                          _confirmedFilter = null;
                        });
                      },
                      backgroundColor: _confirmedFilter!
                          ? Colors.green.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: _confirmedFilter! ? Colors.green.shade700 : Colors.orange.shade700,
                      ),
                    ),
                ],
              ),
            ),
          // Appointments list
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: HiveService.appointmentsBox.listenable(),
              builder: (context, box, _) {
                final appointments = _appointmentService.getAllAppointments(
                  startDate: _startDate,
                  endDate: _endDate,
                  confirmed: _confirmedFilter,
                );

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
                          'No appointments found',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your filters',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: appointments.length,
                  itemBuilder: (context, index) {
                    final appointment = appointments[index];
                    final client = _userService.getUserById(appointment.userId);
                    final clientName = client?.fullName ?? 'Unknown';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          if (client != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AppointmentDetailsPage(
                                  appointment: appointment,
                                  client: client,
                                  isReadOnly: false,
                                ),
                              ),
                            );
                          }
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
                                  color: appointment.confirmed
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  appointment.confirmed ? Icons.check_circle : Icons.schedule,
                                  color: appointment.confirmed ? Colors.green : Colors.orange,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      clientName,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 14,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _formatDate(appointment.appointmentDate),
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      appointment.serviceDescription,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: appointment.confirmed
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  appointment.confirmed ? 'Confirmed' : 'Pending',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: appointment.confirmed ? Colors.green.shade700 : Colors.orange.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: widget.admin.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddAppointmentPage(admin: widget.admin),
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Schedule Appointment'),
            )
          : null,
    );
  }

  Future<void> _showFilterDialog(BuildContext context) async {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    DateTime? tempStartDate = _startDate;
    DateTime? tempEndDate = _endDate;
    bool? tempConfirmedFilter = _confirmedFilter;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.filter_list_rounded, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  const Text('Filter Appointments'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Start Date
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: tempStartDate ?? DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (date != null) {
                          setDialogState(() {
                            tempStartDate = date;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceVariant.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colorScheme.outline.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_outlined, color: colorScheme.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Start Date',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tempStartDate == null
                                        ? 'Not selected'
                                        : _formatDate(tempStartDate!),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // End Date
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: tempEndDate ?? DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (date != null) {
                          setDialogState(() {
                            tempEndDate = date;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceVariant.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colorScheme.outline.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_outlined, color: colorScheme.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'End Date',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tempEndDate == null
                                        ? 'Not selected'
                                        : _formatDate(tempEndDate!),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Confirmed Filter
                    Text(
                      'Status',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RadioListTile<bool?>(
                      title: const Text('All'),
                      value: null,
                      groupValue: tempConfirmedFilter,
                      onChanged: (value) {
                        setDialogState(() {
                          tempConfirmedFilter = value;
                        });
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                    RadioListTile<bool?>(
                      title: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          const SizedBox(width: 8),
                          const Text('Confirmed'),
                        ],
                      ),
                      value: true,
                      groupValue: tempConfirmedFilter,
                      onChanged: (value) {
                        setDialogState(() {
                          tempConfirmedFilter = value;
                        });
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                    RadioListTile<bool?>(
                      title: Row(
                        children: [
                          Icon(Icons.schedule, color: Colors.orange, size: 20),
                          const SizedBox(width: 8),
                          const Text('Not Confirmed'),
                        ],
                      ),
                      value: false,
                      groupValue: tempConfirmedFilter,
                      onChanged: (value) {
                        setDialogState(() {
                          tempConfirmedFilter = value;
                        });
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      tempStartDate = null;
                      tempEndDate = null;
                      tempConfirmedFilter = null;
                    });
                  },
                  child: Text('Reset', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _startDate = tempStartDate;
                      _endDate = tempEndDate;
                      _confirmedFilter = tempConfirmedFilter;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
