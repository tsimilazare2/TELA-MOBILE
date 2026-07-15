import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../clients/presentation/providers/client_providers.dart';
import '../../domain/entities/commande.dart';

class CommandeFormDialog extends ConsumerStatefulWidget {
  final Commande? initialCommande;
  final Future<void> Function(
    String clientId,
    String clientNom,
    String typeCouture,
    String tissu,
    int prix,
    DateTime? dateLivraison,
    String? description,
  ) onSave;

  const CommandeFormDialog({
    this.initialCommande,
    required this.onSave,
    super.key,
  });

  @override
  ConsumerState<CommandeFormDialog> createState() => _CommandeFormDialogState();
}

class _CommandeFormDialogState extends ConsumerState<CommandeFormDialog> {
  late TextEditingController clientNameController;
  late TextEditingController typeCoutureController;
  late TextEditingController tissuController;
  late TextEditingController prixController;
  late TextEditingController descriptionController;
  DateTime? selectedDate;
  String? selectedClientId;
  String clientSearchQuery = '';
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    selectedClientId = widget.initialCommande?.clientId;
    clientNameController = TextEditingController(
      text: widget.initialCommande?.clientNom ?? '',
    );
    typeCoutureController = TextEditingController(
      text: widget.initialCommande?.typeCouture ?? '',
    );
    tissuController = TextEditingController(
      text: widget.initialCommande?.tissu ?? '',
    );
    prixController = TextEditingController(
      text: widget.initialCommande?.prix.toString() ?? '',
    );
    descriptionController = TextEditingController(
      text: widget.initialCommande?.description ?? '',
    );
    selectedDate = widget.initialCommande?.dateLivraisonPrevue;
  }

  @override
  void dispose() {
    clientNameController.dispose();
    typeCoutureController.dispose();
    tissuController.dispose();
    prixController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDeliveryDate(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null) {
      setState(() => selectedDate = pickedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsListProvider);

    return AlertDialog(
      title: Text(
        widget.initialCommande == null
            ? 'Ajouter une commande'
            : 'Modifier la commande',
      ),
      content: SizedBox(
        width: 420,
        child: clientsAsync.when(
          loading: () => const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text('Erreur: $error'),
          data: (clients) {
            final hasClients = clients.isNotEmpty;
            final selectedClient = clients
                .where((client) => client.id == selectedClientId)
                .firstOrNull;

            return SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!hasClients)
                      const Text(
                        'Aucun client disponible. Ajoutez d abord un client avant de creer une commande.',
                      )
                    else ...[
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
                        value: selectedClient?.id,
                        decoration: const InputDecoration(
                            labelText: 'Choisir un client'),
                        items: clients
                            .map(
                              (client) => DropdownMenuItem<String>(
                                value: client.id,
                                child: Text(
                                    '${client.nom} - ${client.telephone}'),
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
                      controller: typeCoutureController,
                      decoration:
                          const InputDecoration(labelText: 'Type de couture'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: tissuController,
                      decoration: const InputDecoration(labelText: 'Tissu'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: prixController,
                      decoration:
                          const InputDecoration(labelText: 'Prix (FCFA)'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requis';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Prix invalide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descriptionController,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDeliveryDate(context),
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          selectedDate == null
                              ? 'Choisir la date de livraison'
                              : 'Livraison: ${selectedDate!.day.toString().padLeft(2, '0')}/${selectedDate!.month.toString().padLeft(2, '0')}/${selectedDate!.year}',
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

            if (!_formKey.currentState!.validate()) {
              return;
            }

            final clientId = selectedClientId ?? const Uuid().v4();
            final clientNom = typedClientName.isNotEmpty
                ? typedClientName
                : selectedClient?.nom ?? 'Client inconnu';

            await widget.onSave(
              clientId,
              clientNom,
              typeCoutureController.text.trim(),
              tissuController.text.trim(),
              int.parse(prixController.text.trim()),
              selectedDate,
              descriptionController.text.trim().isEmpty
                  ? null
                  : descriptionController.text.trim(),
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
