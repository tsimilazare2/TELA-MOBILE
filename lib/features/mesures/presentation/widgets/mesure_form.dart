import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../clients/presentation/providers/client_providers.dart';
import '../../../commandes/domain/entities/commande.dart';
import '../../../commandes/presentation/providers/commande_providers.dart';
import '../../domain/entities/mesure.dart';

class MesureFormDialog extends ConsumerStatefulWidget {
  final Mesure? initialMesure;
  final Future<void> Function(
    String clientId,
    String clientNom,
    String commandeId,
    String commandeLabel,
    String? taille,
    double? tourPoitrine,
    double? tourTaille,
    double? tourHanche,
    double? longueurVetement,
    double? epaule,
    double? bras,
    String? commentaire,
  ) onSave;

  const MesureFormDialog({
    this.initialMesure,
    required this.onSave,
    super.key,
  });

  @override
  ConsumerState<MesureFormDialog> createState() => _MesureFormDialogState();
}

class _MesureFormDialogState extends ConsumerState<MesureFormDialog> {
  late TextEditingController clientNameController;
  late TextEditingController tailleController;
  late TextEditingController tourPoitrineController;
  late TextEditingController tourTailleController;
  late TextEditingController tourHancheController;
  late TextEditingController longueurController;
  late TextEditingController epauleController;
  late TextEditingController brasController;
  late TextEditingController commentaireController;
  String? selectedClientId;
  String? selectedCommandeId;
  String clientSearchQuery = '';
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    selectedClientId = widget.initialMesure?.clientId;
    selectedCommandeId = widget.initialMesure?.commandeId;
    clientNameController = TextEditingController(
      text: widget.initialMesure?.clientNom ?? '',
    );
    tailleController =
        TextEditingController(text: widget.initialMesure?.taille ?? '');
    tourPoitrineController = TextEditingController(
      text: widget.initialMesure?.tourPoitrine?.toString() ?? '',
    );
    tourTailleController = TextEditingController(
      text: widget.initialMesure?.tourTaille?.toString() ?? '',
    );
    tourHancheController = TextEditingController(
      text: widget.initialMesure?.tourHanche?.toString() ?? '',
    );
    longueurController = TextEditingController(
      text: widget.initialMesure?.longueurVetement?.toString() ?? '',
    );
    epauleController = TextEditingController(
      text: widget.initialMesure?.epaule?.toString() ?? '',
    );
    brasController = TextEditingController(
      text: widget.initialMesure?.bras?.toString() ?? '',
    );
    commentaireController = TextEditingController(
      text: widget.initialMesure?.commentaire ?? '',
    );
  }

  @override
  void dispose() {
    clientNameController.dispose();
    tailleController.dispose();
    tourPoitrineController.dispose();
    tourTailleController.dispose();
    tourHancheController.dispose();
    longueurController.dispose();
    epauleController.dispose();
    brasController.dispose();
    commentaireController.dispose();
    super.dispose();
  }

  String _labelForCommande(Commande commande) {
    return '${commande.typeCouture} - ${commande.tissu}';
  }

  double? _parseDouble(String value) {
    return value.trim().isEmpty ? null : double.tryParse(value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final commandesAsync = ref.watch(commandesListProvider);
    final clientsAsync = ref.watch(clientsListProvider);

    return AlertDialog(
      title: Text(
        widget.initialMesure == null
            ? 'Ajouter une mesure'
            : 'Modifier la mesure',
      ),
      content: SizedBox(
        width: 440,
        child: commandesAsync.when(
          loading: () => const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text('Erreur: $error'),
          data: (commandes) {
            return clientsAsync.when(
              loading: () => const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Text('Erreur client: $error'),
              data: (clients) {
                final commandesByClient = <String, Commande>{};
                for (final commande in commandes) {
                  commandesByClient.putIfAbsent(
                      commande.clientId, () => commande);
                }

                final clientOptions = commandesByClient.values.toList()
                  ..sort((a, b) => a.clientNom
                      .toLowerCase()
                      .compareTo(b.clientNom.toLowerCase()));

                final commandesForClient = commandes
                    .where((commande) => commande.clientId == selectedClientId)
                    .toList()
                  ..sort((a, b) => b.date.compareTo(a.date));

                final selectedClient = clients
                    .where((client) => client.id == selectedClientId)
                    .firstOrNull;

                final selectedCommande = commandes
                    .where((commande) => commande.id == selectedCommandeId)
                    .firstOrNull;

                return SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (commandes.isEmpty)
                          const Text(
                            'Aucune commande disponible. Creez d abord une commande avant d enregistrer des mesures.',
                          )
                        else ...[
                          TextFormField(
                            controller: clientNameController,
                            decoration: const InputDecoration(
                              labelText: 'Nom du client',
                              hintText: 'Tapez ou selectionnez un client',
                            ),
                            onChanged: (value) {
                              setState(() {
                                clientSearchQuery = value.trim();
                                if (selectedClient?.nom != value.trim()) {
                                  selectedClientId = null;
                                }
                                if (selectedCommandeId != null &&
                                    selectedCommande?.clientId !=
                                        selectedClientId) {
                                  selectedCommandeId = null;
                                }
                              });
                            },
                            validator: (value) => value == null || value.isEmpty
                                ? 'Requis'
                                : null,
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
                                        client.nom.toLowerCase().contains(
                                            clientSearchQuery.toLowerCase()) ||
                                        client.telephone
                                            .contains(clientSearchQuery))
                                    .map(
                                      (client) => ListTile(
                                        title: Text(client.nom),
                                        subtitle: Text(client.telephone),
                                        onTap: () {
                                          setState(() {
                                            selectedClientId = client.id;
                                            clientNameController.text =
                                                client.nom;
                                            clientSearchQuery = '';
                                            if (selectedCommandeId != null &&
                                                selectedCommande?.clientId !=
                                                    client.id) {
                                              selectedCommandeId = null;
                                            }
                                          });
                                        },
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: clientOptions.any(
                              (commande) =>
                                  commande.clientId == selectedClientId,
                            )
                                ? selectedClientId
                                : null,
                            decoration:
                                const InputDecoration(labelText: 'Client'),
                            items: clientOptions
                                .map(
                                  (commande) => DropdownMenuItem<String>(
                                    value: commande.clientId,
                                    child: Text(
                                        '${commande.clientNom} - ${commande.typeCouture}'),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedClientId = value;
                                if (value != null) {
                                  final client = clients
                                      .where((client) => client.id == value)
                                      .firstOrNull;
                                  if (client != null) {
                                    clientNameController.text = client.nom;
                                  }
                                }
                                if (selectedCommandeId != null &&
                                    !commandes.any(
                                      (commande) =>
                                          commande.id == selectedCommandeId &&
                                          commande.clientId == value,
                                    )) {
                                  selectedCommandeId = null;
                                }
                                clientSearchQuery = '';
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: commandesForClient.any(
                              (commande) => commande.id == selectedCommandeId,
                            )
                                ? selectedCommandeId
                                : null,
                            decoration: const InputDecoration(
                                labelText: 'Commande du client'),
                            items: commandesForClient
                                .map(
                                  (commande) => DropdownMenuItem<String>(
                                    value: commande.id,
                                    child: Text(_labelForCommande(commande)),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() => selectedCommandeId = value);
                            },
                          ),
                          if (selectedCommande != null &&
                              selectedCommande.dateLivraisonPrevue != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Livraison prevue: ${selectedCommande.dateLivraisonPrevue!.day.toString().padLeft(2, '0')}/${selectedCommande.dateLivraisonPrevue!.month.toString().padLeft(2, '0')}/${selectedCommande.dateLivraisonPrevue!.year}',
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: tailleController,
                          decoration:
                              const InputDecoration(labelText: 'Taille'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: tourPoitrineController,
                          decoration: const InputDecoration(
                            labelText: 'Tour de poitrine (cm)',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: tourTailleController,
                          decoration: const InputDecoration(
                              labelText: 'Tour de taille (cm)'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: tourHancheController,
                          decoration: const InputDecoration(
                              labelText: 'Tour de hanche (cm)'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: longueurController,
                          decoration: const InputDecoration(
                            labelText: 'Longueur vetement (cm)',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: epauleController,
                          decoration:
                              const InputDecoration(labelText: 'Epaule (cm)'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: brasController,
                          decoration: const InputDecoration(
                              labelText: 'Longueur bras (cm)'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: commentaireController,
                          decoration:
                              const InputDecoration(labelText: 'Commentaires'),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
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
            final commandes = await ref.read(commandesListProvider.future);
            final selectedCommande = commandes
                .where((commande) => commande.id == selectedCommandeId)
                .firstOrNull;
            final typedClientName = clientNameController.text.trim();

            if (!_formKey.currentState!.validate() || typedClientName.isEmpty) {
              return;
            }

            final clientId = selectedClientId ?? const Uuid().v4();
            final clientNom = typedClientName;
            final commandeId = selectedCommande?.id ?? '';
            final commandeLabel = selectedCommande != null
                ? _labelForCommande(selectedCommande)
                : '';

            await widget.onSave(
              clientId,
              clientNom,
              commandeId,
              commandeLabel,
              tailleController.text.trim().isEmpty
                  ? null
                  : tailleController.text.trim(),
              _parseDouble(tourPoitrineController.text),
              _parseDouble(tourTailleController.text),
              _parseDouble(tourHancheController.text),
              _parseDouble(longueurController.text),
              _parseDouble(epauleController.text),
              _parseDouble(brasController.text),
              commentaireController.text.trim().isEmpty
                  ? null
                  : commentaireController.text.trim(),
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
