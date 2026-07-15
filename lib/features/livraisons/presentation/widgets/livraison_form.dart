import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../clients/presentation/providers/client_providers.dart';
import '../../domain/entities/livraison.dart';

class LivraisonFormDialog extends ConsumerStatefulWidget {
  final Livraison? initialLivraison;
  final Function(
    String commandeId,
    String clientNom,
    DateTime dateLivraison,
    String statut,
    String? notes,
  ) onSave;

  const LivraisonFormDialog({
    this.initialLivraison,
    required this.onSave,
    super.key,
  });

  @override
  ConsumerState<LivraisonFormDialog> createState() =>
      _LivraisonFormDialogState();
}

class _LivraisonFormDialogState extends ConsumerState<LivraisonFormDialog> {
  late TextEditingController commandeIdController;
  late TextEditingController clientNameController;
  late TextEditingController dateController;
  late TextEditingController notesController;
  String? selectedClientId;
  String clientSearchQuery = '';
  String selectedStatut = 'en_attente';
  DateTime selectedDate = DateTime.now();

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    commandeIdController =
        TextEditingController(text: widget.initialLivraison?.commandeId ?? '');
    clientNameController = TextEditingController(
      text: widget.initialLivraison?.clientNom ?? '',
    );
    selectedDate = widget.initialLivraison?.dateLivraison ?? DateTime.now();
    selectedStatut = widget.initialLivraison?.statut ?? 'en_attente';
    notesController =
        TextEditingController(text: widget.initialLivraison?.notes ?? '');
    dateController = TextEditingController(text: _formatDate(selectedDate));
  }

  @override
  void dispose() {
    commandeIdController.dispose();
    clientNameController.dispose();
    dateController.dispose();
    notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        dateController.text = _formatDate(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsListProvider);

    return AlertDialog(
      title: Text(widget.initialLivraison == null
          ? 'Ajouter une livraison'
          : 'Modifier la livraison'),
      content: clientsAsync.when(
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
                  TextFormField(
                    controller: clientNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du client',
                      hintText: 'Tapez le nom du client',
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
                  if (clientSearchQuery.isNotEmpty) const SizedBox(height: 8),
                  if (clientSearchQuery.isNotEmpty)
                    SizedBox(
                      height: 100,
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: clients
                            .where((client) =>
                                client.nom.toLowerCase().contains(
                                    clientSearchQuery.toLowerCase()) ||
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
                    value: selectedClient?.id,
                    decoration:
                        const InputDecoration(labelText: 'Choisir un client'),
                    items: clients
                        .map(
                          (client) => DropdownMenuItem<String>(
                            value: client.id,
                            child: Text('${client.nom} - ${client.telephone}'),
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
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: dateController,
                    decoration: const InputDecoration(
                      labelText: 'Date de livraison',
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    readOnly: true,
                    onTap: () => _selectDate(context),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedStatut,
                    decoration: const InputDecoration(labelText: 'Statut'),
                    items: const [
                      DropdownMenuItem(
                          value: 'en_attente', child: Text('En attente')),
                      DropdownMenuItem(
                          value: 'en_cours', child: Text('En cours')),
                      DropdownMenuItem(value: 'livree', child: Text('Livrée')),
                      DropdownMenuItem(
                          value: 'annulee', child: Text('Annulée')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedStatut = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    decoration: const InputDecoration(labelText: 'Notes'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }
            final clientNom = clientNameController.text.trim();

            widget.onSave(
              commandeIdController.text.trim(),
              clientNom.isEmpty ? 'Client inconnu' : clientNom,
              selectedDate,
              selectedStatut,
              notesController.text.trim().isEmpty
                  ? null
                  : notesController.text.trim(),
            );
            Navigator.pop(context);
          },
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
