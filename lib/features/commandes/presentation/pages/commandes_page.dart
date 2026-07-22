import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../mesures/presentation/providers/commande_mesure_providers.dart';
import '../../../mesures/presentation/providers/referentiel_providers.dart';
import '../../domain/entities/commande.dart';
import '../providers/commande_providers.dart';
import '../widgets/commande_form.dart';

/// Page principale de gestion des commandes.
/// Permet d'ajouter, rechercher, modifier et supprimer des commandes.
class CommandesPage extends ConsumerStatefulWidget {
  const CommandesPage({super.key});

  @override
  ConsumerState<CommandesPage> createState() => _CommandesPageState();
}

class _CommandesPageState extends ConsumerState<CommandesPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final commandesAsync = ref.watch(commandesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des commandes'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher une commande...',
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
        tooltip: 'Nouvelle commande',
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (_) => CommandeFormDialog(
              onSave: (data) async {
                final newCommande = createNewCommande(
                  clientId: data.clientId,
                  clientNom: data.clientNom,
                  typeCouture: data.typeCouture,
                  tissu: data.tissu,
                  prix: data.prix,
                  dateLivraisonPrevue: data.dateLivraison,
                  description: data.notes,
                  genre: data.genre,
                  categorie: data.categorie,
                  couleur: data.couleur,
                  quantite: data.quantite,
                  avance: data.avance,
                  photoPath: data.photoPath,
                );
                await ref.read(addCommandeProvider(newCommande).future);
                // Les mesures sont stockées séparément de la commande.
                await ref.read(
                  saveCommandeMesuresProvider(
                    SaveCommandeMesuresParams(
                      commandeId: newCommande.id,
                      valeurs: data.mesures,
                    ),
                  ).future,
                );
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
          final filteredCommandes = _searchQuery.isEmpty
              ? List<Commande>.from(commandes)
              : commandes
                  .where(
                    (commande) =>
                        commande.clientNom
                            .toLowerCase()
                            .contains(_searchQuery) ||
                        commande.typeCouture
                            .toLowerCase()
                            .contains(_searchQuery) ||
                        commande.tissu.toLowerCase().contains(_searchQuery) ||
                        commande.statut.name
                            .toLowerCase()
                            .contains(_searchQuery),
                  )
                  .toList();

          filteredCommandes.sort((a, b) => b.date.compareTo(a.date));

          if (filteredCommandes.isEmpty) {
            return Center(
              child: Text(
                _searchQuery.isEmpty
                    ? 'Aucune commande'
                    : 'Aucune commande trouvee',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filteredCommandes.length,
            itemBuilder: (context, index) {
              final commande = filteredCommandes[index];
              return GestureDetector(
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => CommandeDetailsDialog(commande: commande),
                  );
                },
                child: CommandeListTile(
                  commande: commande,
                  onEdit: () async {
                    // Charge les mesures existantes pour pré-remplir
                    // le formulaire avant ouverture.
                    final initialMesures = await ref.read(
                      commandeMesuresMapProvider(commande.id).future,
                    );
                    if (!context.mounted) return;
                    showDialog<void>(
                      context: context,
                      builder: (_) => CommandeFormDialog(
                        initialCommande: commande,
                        initialMesures: initialMesures,
                        onSave: (data) async {
                          final updated = commande.copyWith(
                            clientId: data.clientId,
                            clientNom: data.clientNom,
                            typeCouture: data.typeCouture,
                            tissu: data.tissu,
                            prix: data.prix,
                            dateLivraisonPrevue: data.dateLivraison,
                            description: data.notes,
                            genre: data.genre,
                            categorie: data.categorie,
                            couleur: data.couleur,
                            quantite: data.quantite,
                            avance: data.avance,
                            photoPath: data.photoPath,
                          );
                          await ref.read(updateCommandeProvider(updated).future);
                          await ref.read(
                            saveCommandeMesuresProvider(
                              SaveCommandeMesuresParams(
                                commandeId: commande.id,
                                valeurs: data.mesures,
                              ),
                            ).future,
                          );
                        },
                      ),
                    );
                  },
                  onDelete: () {
                    ref.read(deleteCommandeProvider(commande.id).future);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CommandeListTile extends StatelessWidget {
  final Commande commande;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CommandeListTile({
    required this.commande,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        commande.clientNom,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        commande.typeCouture,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    commande.statut.name.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tissu',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade500,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      commande.tissu,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Prix',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade500,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      '${commande.prix} FCFA',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(commande.date),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade500,
                    fontSize: 10,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: onEdit,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      splashRadius: 16,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                      onPressed: onDelete,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      splashRadius: 16,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (commande.statut.name) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class CommandeDetailsDialog extends ConsumerWidget {
  final Commande commande;

  const CommandeDetailsDialog({
    required this.commande,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mesuresAsync = ref.watch(commandeMesuresProvider(commande.id));
    final definitionsAsync = ref.watch(mesureDefinitionsProvider);

    return AlertDialog(
      title: Text('Détails - ${commande.clientNom}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(label: 'Client:', value: commande.clientNom),
            if (commande.genre.isNotEmpty)
              _DetailRow(label: 'Genre:', value: commande.genre),
            if (commande.categorie.isNotEmpty)
              _DetailRow(label: 'Catégorie:', value: commande.categorie),
            _DetailRow(label: 'Type de couture:', value: commande.typeCouture),
            _DetailRow(label: 'Tissu:', value: commande.tissu),
            if (commande.couleur.isNotEmpty)
              _DetailRow(label: 'Couleur:', value: commande.couleur),
            _DetailRow(label: 'Quantité:', value: '${commande.quantite}'),
            _DetailRow(label: 'Prix:', value: '${commande.prix} FCFA'),
            _DetailRow(label: 'Avance:', value: '${commande.avance} FCFA'),
            _DetailRow(label: 'Reste:', value: '${commande.reste} FCFA'),
            _DetailRow(label: 'Statut:', value: commande.statut.name),
            _DetailRow(label: 'Date de commande:', value: _formatDate(commande.date)),
            if (commande.dateLivraisonPrevue != null)
              _DetailRow(
                label: 'Livraison prévue:',
                value: _formatDate(commande.dateLivraisonPrevue!),
              ),
            if (commande.description != null && commande.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Notes:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Text(commande.description ?? ''),
            ],
            mesuresAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Text('Erreur mesures: $error'),
              data: (mesures) {
                if (mesures.isEmpty) return const SizedBox.shrink();
                final definitions = definitionsAsync.valueOrNull ?? [];
                final definitionsById = {
                  for (final definition in definitions) definition.id: definition,
                };
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      'Mesures:',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    ...mesures.map((mesure) {
                      final definition = definitionsById[mesure.mesureId];
                      final nom = definition?.nom ?? mesure.mesureId;
                      final unite = definition?.unite ?? 'cm';
                      return _DetailRow(
                        label: '$nom:',
                        value: '${mesure.valeur} $unite',
                      );
                    }),
                  ],
                );
              },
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
