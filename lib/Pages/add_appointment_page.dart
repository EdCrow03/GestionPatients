import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:student_manager/models/user_hive_model.dart';
import 'package:student_manager/models/appointment_hive_model.dart';
import 'package:student_manager/services/user_service.dart';
import 'package:student_manager/services/appointment_service.dart';
import 'package:student_manager/services/hive_service.dart';
import 'package:intl/intl.dart';

/// Add Appointment Page - Admins can add appointments for clients
class AddAppointmentPage extends StatefulWidget {
  final UserHiveModel? client;
  final UserHiveModel admin;

  const AddAppointmentPage({
    super.key,
    this.client,
    required this.admin,
  });

  @override
  _AddAppointmentPageState createState() => _AddAppointmentPageState();
}

class _AddAppointmentPageState extends State<AddAppointmentPage> {
  final _formKey = GlobalKey<FormState>();
  final AppointmentService _appointmentService = AppointmentService();
  final UserService _userService = UserService();
  final _serviceDescriptionController = TextEditingController();

  UserHiveModel? _selectedClient;
  DateTime? _selectedDate;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _selectedClient = widget.client;
  }

  @override
  void dispose() {
    _serviceDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _addAppointment() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedClient == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 12),
                Text('Please select a client'),
              ],
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 12),
                Text('Please select a date'),
              ],
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      try {
        final appointment = AppointmentHiveModel(
          id: _appointmentService.getNextAppointmentId(),
          userId: _selectedClient!.id,
          createdBy: widget.admin.id,
          appointmentDate: _selectedDate!,
          serviceDescription: _serviceDescriptionController.text.trim(),
          confirmed: _confirmed,
          createdAt: DateTime.now(),
        );

        await _appointmentService.addAppointment(appointment);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Appointment scheduled successfully!'),
                ],
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Error: ${e.toString()}')),
                ],
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.client != null 
            ? 'Schedule Appointment - ${widget.client!.fullName}'
            : 'Schedule Appointment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, color: colorScheme.primary, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'New Appointment',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Fill in the information below',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Client selector (only if client not pre-selected)
              if (widget.client == null) ...[
                ValueListenableBuilder(
                  valueListenable: HiveService.usersBox.listenable(),
                  builder: (context, box, _) {
                    final clients = _userService.getClients();
                    
                    if (clients.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: colorScheme.error),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'No clients available',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    
                    UserHiveModel? validSelectedClient;
                    if (_selectedClient != null && clients.isNotEmpty) {
                      try {
                        final found = clients.firstWhere(
                          (c) => c.id == _selectedClient!.id,
                        );
                        validSelectedClient = found;
                      } catch (e) {
                        validSelectedClient = null;
                        if (mounted) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                _selectedClient = null;
                              });
                            }
                          });
                        }
                      }
                    }
                    
                    final uniqueClients = <int, UserHiveModel>{};
                    for (var client in clients) {
                      if (!uniqueClients.containsKey(client.id)) {
                        uniqueClients[client.id] = client;
                      }
                    }
                    final clientsList = uniqueClients.values.toList();
                    
                    return DropdownButtonFormField<UserHiveModel>(
                      decoration: InputDecoration(
                        labelText: 'Select a client',
                        prefixIcon: Icon(Icons.person_outline, color: colorScheme.primary),
                      ),
                      value: validSelectedClient,
                      items: clientsList.map((client) {
                        return DropdownMenuItem<UserHiveModel>(
                          value: client,
                          child: Text(client.fullName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedClient = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a client';
                        }
                        return null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
              // Date picker
              InkWell(
                onTap: () => _selectDate(context),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceVariant.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedDate == null 
                          ? colorScheme.outline.withOpacity(0.3)
                          : colorScheme.primary,
                      width: _selectedDate == null ? 1 : 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        color: colorScheme.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Appointment Date',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedDate == null
                                  ? 'Select date'
                                  : _formatDate(_selectedDate!),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              if (_selectedDate == null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    'Please select a date',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              // Service Description field
              TextFormField(
                controller: _serviceDescriptionController,
                decoration: InputDecoration(
                  labelText: 'Service Description',
                  hintText: 'Describe the service...',
                  prefixIcon: Icon(Icons.description_outlined, color: colorScheme.primary),
                ),
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a service description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Confirmed checkbox
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.outline.withOpacity(0.2),
                  ),
                ),
                child: CheckboxListTile(
                  title: Text(
                    'Confirmed',
                    style: theme.textTheme.bodyLarge,
                  ),
                  subtitle: Text(
                    'Check if the appointment is confirmed',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  value: _confirmed,
                  onChanged: (value) {
                    setState(() {
                      _confirmed = value ?? false;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 40),
              // Submit button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _addAppointment,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Schedule Appointment'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
