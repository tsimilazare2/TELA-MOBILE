import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../shared/services/appointment_reminder_service.dart';
import '../../../clients/presentation/providers/client_providers.dart';
import '../../domain/entities/rendezvous.dart';

class RendezVousFormDialog extends ConsumerStatefulWidget {
  final RendezVous? initialRendezVous;
  final Future<void> Function(
    String clientId,
    String clientNom,
    DateTime dateHeure,
    String description,
    String statut,
    String? notes,
    List<int> reminderDaysBefore,
    int? reminderHour,
    int? reminderMinute,
  ) onSave;

  const RendezVousFormDialog({
    this.initialRendezVous,
    required this.onSave,
    super.key,
  });

  @override
  ConsumerState<RendezVousFormDialog> createState() =>
      _RendezVousFormDialogState();
}

class _RendezVousFormDialogState extends ConsumerState<RendezVousFormDialog> {
  late TextEditingController dateTimeController;
  late TextEditingController descriptionController;
  late TextEditingController notesController;
  String selectedStatut = 'planifie';
  String? selectedClientId;
  String clientSearchQuery = '';
  late TextEditingController clientNameController;
  DateTime selectedDateTime = DateTime.now();
  late Set<int> selectedReminderDays;
  TimeOfDay? selectedReminderTime;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    selectedClientId = widget.initialRendezVous?.clientId;
    selectedDateTime = widget.initialRendezVous?.dateHeure ?? DateTime.now();
    selectedStatut = widget.initialRendezVous?.statut ?? 'planifie';
    selectedReminderDays =
        (widget.initialRendezVous?.reminderDaysBefore ?? const <int>[]).toSet();
    selectedReminderTime = widget.initialRendezVous?.reminderHour != null &&
            widget.initialRendezVous?.reminderMinute != null
        ? TimeOfDay(
            hour: widget.initialRendezVous!.reminderHour!,
            minute: widget.initialRendezVous!.reminderMinute!,
          )
        : TimeOfDay.fromDateTime(selectedDateTime);
    clientNameController = TextEditingController(
      text: widget.initialRendezVous?.clientNom ?? '',
    );
    descriptionController = TextEditingController(
      text: widget.initialRendezVous?.description ?? '',
    );
    notesController = TextEditingController(
      text: widget.initialRendezVous?.notes ?? '',
    );
    dateTimeController = TextEditingController(
      text: _formatDateTime(selectedDateTime),
    );
  }

  @override
  void dispose() {
    clientNameController.dispose();
    dateTimeController.dispose();
    descriptionController.dispose();
    notesController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _labelForReminderDay(int daysBefore) {
    if (daysBefore == 7) {
      return '1 semaine avant';
    }
    if (daysBefore == 1) {
      return '1 jour avant';
    }
    return '$daysBefore jours avant';
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate == null) {
      return;
    }
    if (!context.mounted) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
    );
    if (pickedTime == null) {
      return;
    }

    setState(() {
      selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      dateTimeController.text = _formatDateTime(selectedDateTime);
      selectedReminderTime ??= TimeOfDay.fromDateTime(selectedDateTime);
    });
  }

  Future<void> _selectReminderTime(BuildContext context) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime:
          selectedReminderTime ?? TimeOfDay.fromDateTime(selectedDateTime),
    );
    if (pickedTime != null) {
      setState(() => selectedReminderTime = pickedTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsListProvider);

    return AlertDialog(
      title: Text(
        widget.initialRendezVous == null
            ? 'Ajouter un rendez-vous'
            : 'Modifier le rendez-vous',
      ),
      content: SizedBox(
        width: 440,
        child: clientsAsync.when(
          loading: () => const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text('Erreur: $error'),
          data: (clients) {
            final selectedClient = clients
                .where((client) => client.id == selectedClientId)
                .firstOrNull;

            return SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (clients.isEmpty)
                      const Text(
                        'Aucun client disponible. Ajoutez d abord un client avant de planifier un rendez-vous.',
                      )
                    else ...[
                      TextFormField(
                        controller: clientNameController,
                        decoration: const InputDecoration(
                          labelText: 'Nom du client',
                          hintText: 'Tapez ou sélectionnez un client',
                        ),
                        onChanged: (value) {
                          setState(() {
                            clientSearchQuery = value.trim();
                            if (selectedClient?.nom != value.trim()) {
                              selectedClientId = null;
                            }
                          });
                        },
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Requis' : null,
                      ),
                      if (clientSearchQuery.isNotEmpty)
                        const SizedBox(height: 8),
                      if (clientSearchQuery.isNotEmpty)
                        SizedBox(
                          height: 100,
                          child: ListView(
                            padding: EdgeInsets.zero,
                            children: clients
                                .where((client) =>
                                    client.nom
                                        .toLowerCase()
                                        .contains(clientSearchQuery.toLowerCase()) ||
                                    client.telephone.contains(clientSearchQuery))
                                .map(
                                  (client) => ListTile(
                                    title: Text(client.nom),
                                    subtitle: Text(client.telephone),
                                    onTap: () {
                                      setState(() {
                                        selectedClientId = client.id;
                                        clientNameController.text = client.nom;
                                        clientSearchQuery = '';
                                      });
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedClient?.id,
                        decoration: const InputDecoration(labelText: 'Client'),
                        items: clients
                            .map(
                              (client) => DropdownMenuItem<String>(
                                value: client.id,
                                child:
                                    Text('${client.nom} - ${client.telephone}'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          final selected = clients
                              .where((client) => client.id == value)
                              .firstOrNull;
                          setState(() {
                            selectedClientId = value;
                            if (selected != null) {
                              clientNameController.text = selected.nom;
                            }
                            clientSearchQuery = '';
                          });
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: dateTimeController,
                      decoration: const InputDecoration(
                        labelText: 'Date et heure',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: () => _selectDateTime(context),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descriptionController,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatut,
                      decoration: const InputDecoration(labelText: 'Statut'),
                      items: const [
                        DropdownMenuItem(
                          value: 'planifie',
                          child: Text('Planifie'),
                        ),
                        DropdownMenuItem(
                          value: 'confirme',
                          child: Text('Confirme'),
                        ),
                        DropdownMenuItem(
                          value: 'annule',
                          child: Text('Annule'),
                        ),
                        DropdownMenuItem(
                          value: 'termine',
                          child: Text('Termine'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedStatut = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesController,
                      decoration: const InputDecoration(labelText: 'Notes'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Rappels de notification',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppointmentReminderService.supportedReminderDays
                          .map(
                            (daysBefore) => FilterChip(
                              label: Text(_labelForReminderDay(daysBefore)),
                              selected:
                                  selectedReminderDays.contains(daysBefore),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    selectedReminderDays.add(daysBefore);
                                  } else {
                                    selectedReminderDays.remove(daysBefore);
                                  }
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _selectReminderTime(context),
                        icon: const Icon(Icons.alarm),
                        label: Text(
                          'Heure du rappel: ${selectedReminderTime?.format(context) ?? '--:--'}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () async {
            final navigator = Navigator.of(context);
            final clients = await ref.read(clientsListProvider.future);
            final selectedClient = clients
                .where((client) => client.id == selectedClientId)
                .firstOrNull;
            final typedClientName = clientNameController.text.trim();

            if (!_formKey.currentState!.validate() || typedClientName.isEmpty) {
              return;
            }

            final clientId = selectedClientId ?? const Uuid().v4();
            final clientNom = selectedClient?.nom ?? typedClientName;
            final reminderDays = selectedReminderDays.toList()..sort();

            await widget.onSave(
              clientId,
              clientNom,
              selectedDateTime,
              descriptionController.text.trim(),
              selectedStatut,
              notesController.text.trim().isEmpty
                  ? null
                  : notesController.text.trim(),
              reminderDays,
              reminderDays.isEmpty ? null : selectedReminderTime?.hour,
              reminderDays.isEmpty ? null : selectedReminderTime?.minute,
            );

            if (mounted) {
              navigator.pop();
            }
          },
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
