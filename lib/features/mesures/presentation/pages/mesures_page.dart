import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/compact_badge.dart';
import '../../../../core/widgets/compact_list_card.dart';
import '../../../../shared/services/local_auth_service.dart';
import '../../../commandes/domain/entities/commande.dart';
import '../../../commandes/presentation/providers/commande_providers.dart';
import '../../domain/entities/mesure.dart';
import '../providers/mesure_providers.dart';
import '../widgets/mesure_form.dart';

/// Page principale de gestion des mesures.
/// Permet d'enregistrer et de consulter les mesures liées aux clients et commandes.
class MesuresPage extends ConsumerStatefulWidget {
  const MesuresPage({super.key});

  @override
  ConsumerState<MesuresPage> createState() => _MesuresPageState();
}

class _MesuresPageState extends ConsumerState<MesuresPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _resolvedClientName(
      Mesure mesure, Map<String, Commande> commandesById) {
    return commandesById[mesure.commandeId]?.clientNom ?? mesure.clientNom;
  }

  String _resolvedCommandeLabel(
    Mesure mesure,
    Map<String, Commande> commandesById,
  ) {
    final commande = commandesById[mesure.commandeId];
    if (commande != null) {
      return '${commande.typeCouture} - ${commande.tissu}';
    }
    if (mesure.commandeLabel.isNotEmpty) {
      return mesure.commandeLabel;
    }
    return 'Commande non trouvee';
  }

  @override
  Widget build(BuildContext context) {
    final mesuresAsync = ref.watch(mesuresListProvider);
    final commandesAsync = ref.watch(commandesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des mesures'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher une mesure...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nouvelle mesure',
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (_) => MesureFormDialog(
              onSave: (
                clientId,
                clientNom,
                commandeId,
                commandeLabel,
                taille,
                tourPoitrine,
                tourTaille,
                tourHanche,
                longueurVetement,
                epaule,
                bras,
                commentaire,
              ) async {
                final newMesure = createNewMesure(
                  couturierId: LocalAuthService.currentCouturierId ?? '',
                  clientId: clientId,
                  commandeId: commandeId,
                  commandeLabel: commandeLabel,
                  clientNom: clientNom,
                  taille: taille,
                  tourPoitrine: tourPoitrine,
                  tourTaille: tourTaille,
                  tourHanche: tourHanche,
                  longueurVetement: longueurVetement,
                  epaule: epaule,
                  bras: bras,
                  commentaire: commentaire,
                );
                await ref.read(addMesureProvider(newMesure).future);
              },
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: commandesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
        data: (commandes) {
          final commandesById = {
            for (final commande in commandes) commande.id: commande,
          };

          return mesuresAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Erreur: $error')),
            data: (mesures) {
              final filteredMesures = mesures.where((mesure) {
                if (_searchQuery.isEmpty) {
                  return true;
                }
                final clientNom =
                    _resolvedClientName(mesure, commandesById).toLowerCase();
                final commandeLabel =
                    _resolvedCommandeLabel(mesure, commandesById).toLowerCase();
                return clientNom.contains(_searchQuery) ||
                    commandeLabel.contains(_searchQuery) ||
                    (mesure.taille?.toLowerCase().contains(_searchQuery) ??
                        false) ||
                    (mesure.commentaire?.toLowerCase().contains(_searchQuery) ??
                        false);
              }).toList()
                ..sort(
                  (a, b) =>
                      b.dateEnregistrement.compareTo(a.dateEnregistrement),
                );

              if (filteredMesures.isEmpty) {
                return Center(
                  child: Text(
                    _searchQuery.isEmpty
                        ? 'Aucune mesure enregistree'
                        : 'Aucune mesure trouvee',
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: filteredMesures.length,
                itemBuilder: (context, index) {
                  final mesure = filteredMesures[index];
                  final clientNom = _resolvedClientName(mesure, commandesById);
                  final commandeLabel =
                      _resolvedCommandeLabel(mesure, commandesById);

                  return GestureDetector(
                    onTap: () {
                      showDialog<void>(
                        context: context,
                        builder: (_) => MesureDetailsDialog(
                          mesure: mesure,
                          clientNom: clientNom,
                          commandeLabel: commandeLabel,
                        ),
                      );
                    },
                    child: MesureListTile(
                      mesure: mesure,
                      clientNom: clientNom,
                      commandeLabel: commandeLabel,
                      onEdit: () {
                        showDialog<void>(
                          context: context,
                          builder: (_) => MesureFormDialog(
                            initialMesure: mesure.copyWith(
                              clientNom: clientNom,
                              commandeLabel: commandeLabel,
                            ),
                            onSave: (
                              clientId,
                              clientNom,
                              commandeId,
                              commandeLabel,
                              taille,
                              tourPoitrine,
                              tourTaille,
                              tourHanche,
                              longueurVetement,
                              epaule,
                              bras,
                              commentaire,
                            ) async {
                              final updatedMesure = mesure.copyWith(
                                clientId: clientId,
                                clientNom: clientNom,
                                commandeId: commandeId,
                                commandeLabel: commandeLabel,
                                taille: taille,
                                tourPoitrine: tourPoitrine,
                                tourTaille: tourTaille,
                                tourHanche: tourHanche,
                                longueurVetement: longueurVetement,
                                epaule: epaule,
                                bras: bras,
                                commentaire: commentaire,
                              );
                              await ref.read(
                                  updateMesureProvider(updatedMesure).future);
                            },
                          ),
                        );
                      },
                      onDelete: () {
                        ref.read(deleteMesureProvider(mesure.id).future);
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class MesureListTile extends StatelessWidget {
  final Mesure mesure;
  final String clientNom;
  final String commandeLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const MesureListTile({
    required this.mesure,
    required this.clientNom,
    required this.commandeLabel,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final essentialMeasurements = <String>[];
    if (mesure.taille != null) essentialMeasurements.add('Taille ${mesure.taille!}');
    if (mesure.tourPoitrine != null && essentialMeasurements.length < 2) {
      essentialMeasurements.add('Poitrine: ${mesure.tourPoitrine} cm');
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final extraMeasurementCount = [
      mesure.tourTaille,
      mesure.tourHanche,
      mesure.longueurVetement,
      mesure.epaule,
      mesure.bras,
    ].where((value) => value != null).length;

    return CompactListCard(
      onTap: () {
        showDialog<void>(
          context: context,
          builder: (_) => MesureDetailsDialog(
            mesure: mesure,
            clientNom: clientNom,
            commandeLabel: commandeLabel,
          ),
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: colorScheme.primary.withOpacity(0.12),
            child: Icon(Icons.straighten_outlined, color: colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        clientNom,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 18),
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            onEdit();
                            break;
                          case 'delete':
                            onDelete();
                            break;
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem<String>(
                          value: 'edit',
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.edit_outlined),
                            title: Text('Modifier'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading:
                                Icon(Icons.delete_outline, color: Colors.red),
                            title: Text('Supprimer'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  commandeLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (essentialMeasurements.isNotEmpty)
                      ...essentialMeasurements.map(
                        (measurement) => CompactBadge(
                          label: measurement,
                          icon: Icons.straighten_outlined,
                        ),
                      ),
                    if (extraMeasurementCount > 0)
                      CompactBadge(
                        label: '+ $extraMeasurementCount détails',
                        icon: Icons.more_horiz,
                        backgroundColor: colorScheme.primary.withOpacity(0.08),
                        foregroundColor: colorScheme.primary,
                      ),
                    CompactBadge(
                      label: _formatDate(mesure.dateEnregistrement),
                      icon: Icons.event_outlined,
                      backgroundColor: Colors.grey.withOpacity(0.10),
                      foregroundColor: Colors.grey.shade700,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class MesureDetailsDialog extends StatelessWidget {
  final Mesure mesure;
  final String clientNom;
  final String commandeLabel;

  const MesureDetailsDialog({
    required this.mesure,
    required this.clientNom,
    required this.commandeLabel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Mesures - $clientNom'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(label: 'Client:', value: clientNom),
            _DetailRow(label: 'Commande:', value: commandeLabel),
            if (mesure.taille != null)
              _DetailRow(label: 'Taille:', value: mesure.taille!),
            if (mesure.tourPoitrine != null)
              _DetailRow(label: 'Tour de poitrine:', value: '${mesure.tourPoitrine} cm'),
            if (mesure.tourTaille != null)
              _DetailRow(label: 'Tour de taille:', value: '${mesure.tourTaille} cm'),
            if (mesure.tourHanche != null)
              _DetailRow(label: 'Tour de hanche:', value: '${mesure.tourHanche} cm'),
            if (mesure.longueurVetement != null)
              _DetailRow(label: 'Longueur vêtement:', value: '${mesure.longueurVetement} cm'),
            if (mesure.epaule != null)
              _DetailRow(label: 'Épaule:', value: '${mesure.epaule} cm'),
            if (mesure.bras != null)
              _DetailRow(label: 'Bras:', value: '${mesure.bras} cm'),
            if (mesure.commentaire != null && mesure.commentaire!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Commentaire:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Text(mesure.commentaire!),
            ],
            const SizedBox(height: 12),
            Text(
              'Enregistrée le ${_formatDate(mesure.dateEnregistrement)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
