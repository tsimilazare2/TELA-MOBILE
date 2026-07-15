import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text(
            '${livraison.clientNom} - ${_getStatutLabel(livraison.statut)}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Date: ${livraison.dateLivraison.day}/${livraison.dateLivraison.month}/${livraison.dateLivraison.year}'),
            if (livraison.notes != null && livraison.notes!.isNotEmpty)
              Text('Notes: ${livraison.notes}'),
          ],
        ),
        isThreeLine: livraison.notes != null && livraison.notes!.isNotEmpty,
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(onTap: onEdit, child: const Text('Modifier')),
            PopupMenuItem(onTap: onDelete, child: const Text('Supprimer')),
          ],
        ),
      ),
    );
  }
}
