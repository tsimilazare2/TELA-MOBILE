import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/compact_badge.dart';
import '../../../../core/widgets/compact_list_card.dart';
import 'package:tela/shared/services/local_auth_service.dart';
import '../../domain/entities/livraison.dart';
import '../providers/livraison_providers.dart';
import '../widgets/livraison_form.dart';

/// Page principale de gestion des livraisons.
/// Permet de créer, rechercher et suivre les statuts de livraison.
class LivraisonsPage extends ConsumerStatefulWidget {
  const LivraisonsPage({super.key});

  @override
  ConsumerState<LivraisonsPage> createState() => _LivraisonsPageState();
}

class _LivraisonsPageState extends ConsumerState<LivraisonsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final livraisonsAsync = ref.watch(livraisonsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des livraisons'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher une livraison...',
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
        tooltip: 'Nouvelle livraison',
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => LivraisonFormDialog(
              onSave: (
                commandeId,
                clientNom,
                dateLivraison,
                statut,
                notes,
              ) {
                final couturierId = LocalAuthService.currentCouturierId ?? '';
                final newLivraison = createNewLivraison(
                  couturierId: couturierId,
                  commandeId: commandeId,
                  clientNom: clientNom,
                  dateLivraison: dateLivraison,
                  statut: statut,
                  notes: notes,
                );
                ref.read(addLivraisonProvider(newLivraison));
              },
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: livraisonsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
        data: (livraisons) {
          final filteredLivraisons = _searchQuery.isEmpty
              ? livraisons
              : livraisons
                  .where((livraison) =>
                      livraison.clientNom
                          .toLowerCase()
                          .contains(_searchQuery) ||
                      livraison.statut.toLowerCase().contains(_searchQuery) ||
                      livraison.notes?.toLowerCase().contains(_searchQuery) ==
                          true)
                  .toList();

          if (filteredLivraisons.isEmpty) {
            return Center(
              child: Text(_searchQuery.isEmpty
                  ? 'Aucune livraison enregistrée'
                  : 'Aucune livraison trouvée'),
            );
          }
          return ListView.builder(
            itemCount: filteredLivraisons.length,
            itemBuilder: (context, index) {
              final livraison = filteredLivraisons[index];
              return LivraisonListTile(
                livraison: livraison,
                onEdit: () {
                  showDialog(
                    context: context,
                    builder: (_) => LivraisonFormDialog(
                      initialLivraison: livraison,
                      onSave: (
                        commandeId,
                        clientNom,
                        dateLivraison,
                        statut,
                        notes,
                      ) {
                        final updatedLivraison = livraison.copyWith(
                          commandeId: commandeId,
                          dateLivraison: dateLivraison,
                          statut: statut,
                          notes: notes,
                        );
                        ref.read(updateLivraisonProvider(updatedLivraison));
                      },
                    ),
                  );
                },
                onDelete: () {
                  ref.read(deleteLivraisonProvider(livraison.id));
                },
              );
            },
          );
        },
      ),
    );
  }
}

class LivraisonListTile extends StatelessWidget {
  final Livraison livraison;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LivraisonListTile({
    required this.livraison,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'en_attente':
        return 'En attente';
      case 'en_cours':
        return 'En cours';
      case 'livree':
        return 'Livrée';
      case 'annulee':
        return 'Annulée';
      default:
        return statut;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatutColor(livraison.statut);

    return CompactListCard(
      onTap: onEdit,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: statusColor.withOpacity(0.12),
            child: Icon(Icons.local_shipping_outlined, color: statusColor),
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
                        livraison.clientNom,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    CompactBadge(
                      label: _getStatutLabel(livraison.statut),
                      icon: Icons.local_offer_outlined,
                      backgroundColor: statusColor.withOpacity(0.10),
                      foregroundColor: statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CompactBadge(
                      label:
                          '${livraison.dateLivraison.day.toString().padLeft(2, '0')}/${livraison.dateLivraison.month.toString().padLeft(2, '0')}/${livraison.dateLivraison.year}',
                      icon: Icons.event_outlined,
                    ),
                    if (livraison.notes != null && livraison.notes!.isNotEmpty)
                      CompactBadge(
                        label: 'Note ajoutée',
                        icon: Icons.sticky_note_2_outlined,
                        backgroundColor: Colors.orange.withOpacity(0.10),
                        foregroundColor: Colors.orange,
                      )
                    else
                      CompactBadge(
                        label: 'Sans note',
                        icon: Icons.notes_outlined,
                        backgroundColor: Colors.grey.withOpacity(0.10),
                        foregroundColor: Colors.grey.shade700,
                      ),
                  ],
                ),
                if (livraison.notes != null && livraison.notes!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    livraison.notes!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Touchez pour modifier',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                    const Spacer(),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'en_attente':
        return Colors.orange;
      case 'en_cours':
        return Colors.blue;
      case 'livree':
        return Colors.green;
      case 'annulee':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
