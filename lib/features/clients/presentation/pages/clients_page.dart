import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../commandes/domain/entities/commande.dart';
import '../../../commandes/presentation/providers/commande_providers.dart';
import '../../../mesures/domain/entities/mesure.dart';
import '../../../mesures/presentation/providers/mesure_providers.dart';
import '../../../rendezvous/domain/entities/rendezvous.dart';
import '../../../rendezvous/presentation/providers/rendezvous_providers.dart';
import '../../domain/entities/client.dart';
import '../providers/client_providers.dart';
import '../widgets/client_form.dart';

enum _ClientSortField {
  nom,
  telephone,
  adresse,
  annee,
  mois,
  dateEnregistrement,
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

String _formatDateTime(DateTime date) {
  return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

/// Page principale de gestion des clients.
/// Affiche la liste des clients et permet d'ajouter, de modifier et de supprimer un client.
class ClientsPage extends ConsumerStatefulWidget {
  const ClientsPage({super.key});

  @override
  ConsumerState<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends ConsumerState<ClientsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _sortColumnIndex;
  bool _sortAscending = true;
  _ClientSortField _sortField = _ClientSortField.dateEnregistrement;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Client> _sortClients(List<Client> clients) {
    final sortedClients = List<Client>.from(clients);
    sortedClients.sort((a, b) {
      late int compareValue;
      switch (_sortField) {
        case _ClientSortField.nom:
          compareValue = a.nom.toLowerCase().compareTo(b.nom.toLowerCase());
          break;
        case _ClientSortField.telephone:
          compareValue = a.telephone.compareTo(b.telephone);
          break;
        case _ClientSortField.adresse:
          compareValue =
              a.adresse.toLowerCase().compareTo(b.adresse.toLowerCase());
          break;
        case _ClientSortField.annee:
          compareValue =
              a.dateEnregistrement.year.compareTo(b.dateEnregistrement.year);
          break;
        case _ClientSortField.mois:
          compareValue =
              a.dateEnregistrement.month.compareTo(b.dateEnregistrement.month);
          break;
        case _ClientSortField.dateEnregistrement:
          compareValue = a.dateEnregistrement.compareTo(b.dateEnregistrement);
          break;
      }
      return _sortAscending ? compareValue : -compareValue;
    });
    return sortedClients;
  }

  void _updateSort(int columnIndex, _ClientSortField field, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortField = field;
      _sortAscending = ascending;
    });
  }

  List<Commande> _commandesForClient(
      List<Commande> commandes, String clientId) {
    final result = commandes
        .where((commande) => commande.clientId == clientId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  List<Mesure> _mesuresForClient(
    List<Mesure> mesures,
    Client client,
    Map<String, Commande> commandesById,
  ) {
    final result = mesures.where((mesure) {
      final commande = commandesById[mesure.commandeId];
      final resolvedClientId = commande?.clientId ?? mesure.clientId;
      final resolvedClientNom = commande?.clientNom ?? mesure.clientNom;
      return resolvedClientId == client.id ||
          (resolvedClientId.isEmpty &&
              resolvedClientNom.toLowerCase() == client.nom.toLowerCase());
    }).toList()
      ..sort((a, b) => b.dateEnregistrement.compareTo(a.dateEnregistrement));
    return result;
  }

  List<RendezVous> _rendezVousForClient(
    List<RendezVous> rendezvous,
    String clientId,
  ) {
    final result = rendezvous.where((rv) => rv.clientId == clientId).toList()
      ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));
    return result;
  }

  Future<void> _showDeleteDialog(BuildContext context, Client client) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text(
          'Cette action supprimera le client et toutes ses donnees associees.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              ref.read(deleteClientProvider(client.id).future);
              Navigator.pop(dialogContext);
            },
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsListProvider);
    final commandesAsync = ref.watch(commandesListProvider);
    final mesuresAsync = ref.watch(mesuresListProvider);
    final rendezvousAsync = ref.watch(rendezvousListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des clients'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un client...',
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
        tooltip: 'Nouveau client',
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (_) => ClientFormDialog(
              onSave: (nom, telephone, adresse) {
                final newClient = createNewClient(
                  nom: nom,
                  telephone: telephone,
                  adresse: adresse,
                );
                ref.read(addClientProvider(newClient).future);
              },
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: clientsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
        data: (clients) {
          return commandesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Erreur: $error')),
            data: (commandes) {
              return mesuresAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Erreur: $error')),
                data: (mesures) {
                  return rendezvousAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(child: Text('Erreur: $error')),
                    data: (rendezvous) {
                      final commandesById = {
                        for (final commande in commandes) commande.id: commande,
                      };

                      final filteredClients = _searchQuery.isEmpty
                          ? clients
                          : clients
                              .where(
                                (client) =>
                                    client.nom
                                        .toLowerCase()
                                        .contains(_searchQuery) ||
                                    client.telephone.contains(_searchQuery) ||
                                    client.adresse
                                        .toLowerCase()
                                        .contains(_searchQuery),
                              )
                              .toList();

                      if (filteredClients.isEmpty) {
                        return Center(
                          child: Text(
                            _searchQuery.isEmpty
                                ? 'Aucun client'
                                : 'Aucun client trouve',
                          ),
                        );
                      }

                      final sortedClients = _sortClients(filteredClients);

                      return ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: sortedClients.length,
                        itemBuilder: (context, index) {
                          final client = sortedClients[index];
                          final clientCommandes =
                              _commandesForClient(commandes, client.id);
                          final clientMesures = _mesuresForClient(
                            mesures,
                            client,
                            commandesById,
                          );
                          final clientRendezVous =
                              _rendezVousForClient(rendezvous, client.id);

                          return GestureDetector(
                            onTap: () {
                              showDialog<void>(
                                context: context,
                                builder: (_) => ClientDetailsDialog(
                                  client: client,
                                  commandes: clientCommandes,
                                  mesures: clientMesures,
                                  rendezvous: clientRendezVous,
                                  commandesById: commandesById,
                                ),
                              );
                            },
                            child: Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              elevation: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                client.nom,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  const Icon(Icons.phone,
                                                      size: 16),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    client.telephone,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  const Icon(Icons.location_on,
                                                      size: 16),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      client.adresse,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit),
                                              onPressed: () {
                                                showDialog<void>(
                                                  context: context,
                                                  builder: (_) =>
                                                      ClientFormDialog(
                                                    initialClient: client,
                                                    onSave: (nom, telephone,
                                                        adresse) {
                                                      final updated =
                                                          client.copyWith(
                                                        nom: nom,
                                                        telephone: telephone,
                                                        adresse: adresse,
                                                      );
                                                      ref.read(
                                                        updateClientProvider(
                                                                updated)
                                                            .future,
                                                      );
                                                    },
                                                  ),
                                                );
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete,
                                                  color: Colors.red),
                                              onPressed: () {
                                                _showDeleteDialog(
                                                    context, client);
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 16,
                                      children: [
                                        _InfoChip(
                                          icon: Icons.receipt_long,
                                          label: 'Commandes',
                                          count: clientCommandes.length,
                                        ),
                                        _InfoChip(
                                          icon: Icons.straighten,
                                          label: 'Mesures',
                                          count: clientMesures.length,
                                        ),
                                        _InfoChip(
                                          icon: Icons.event_available,
                                          label: 'Rendez-vous',
                                          count: clientRendezVous.length,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Enregistré le ${_formatDate(client.dateEnregistrement)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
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

class ClientDetailsDialog extends StatelessWidget {
  final Client client;
  final List<Commande> commandes;
  final List<Mesure> mesures;
  final List<RendezVous> rendezvous;
  final Map<String, Commande> commandesById;

  const ClientDetailsDialog({
    required this.client,
    required this.commandes,
    required this.mesures,
    required this.rendezvous,
    required this.commandesById,
    super.key,
  });

  String _commandeLabel(Mesure mesure) {
    final commande = commandesById[mesure.commandeId];
    if (commande != null) {
      return '${commande.typeCouture} - ${commande.tissu}';
    }
    if (mesure.commandeLabel.isNotEmpty) {
      return mesure.commandeLabel;
    }
    return 'Commande non trouvee';
  }

  String _reminderSummary(RendezVous rendezVous) {
    if (rendezVous.reminderDaysBefore.isEmpty) {
      return 'Aucun rappel';
    }
    final labels = rendezVous.reminderDaysBefore.map((daysBefore) {
      if (daysBefore == 7) {
        return '1 semaine';
      }
      if (daysBefore == 1) {
        return '1 jour';
      }
      return '$daysBefore jours';
    }).join(', ');
    final reminderTime =
        '${(rendezVous.reminderHour ?? rendezVous.dateHeure.hour).toString().padLeft(2, '0')}:${(rendezVous.reminderMinute ?? rendezVous.dateHeure.minute).toString().padLeft(2, '0')}';
    return '$labels a $reminderTime';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(client.nom),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Telephone: ${client.telephone}'),
              Text('Adresse: ${client.adresse}'),
              Text('Enregistre le: ${_formatDate(client.dateEnregistrement)}'),
              const SizedBox(height: 16),
              Text(
                'Resume',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text('Commandes: ${commandes.length}'),
              Text('Mesures: ${mesures.length}'),
              Text('Rendez-vous: ${rendezvous.length}'),
              const SizedBox(height: 16),
              Text(
                'Commandes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (commandes.isEmpty)
                const Text('Aucune commande')
              else
                ...commandes.map(
                  (commande) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${commande.typeCouture} - ${commande.tissu}'),
                    subtitle: Text(
                      '${commande.prix} FCFA - ${commande.statut.name}',
                    ),
                    trailing: Text(_formatDate(commande.date)),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Mesures',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (mesures.isEmpty)
                const Text('Aucune mesure')
              else
                ...mesures.map(
                  (mesure) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(_commandeLabel(mesure)),
                    subtitle: Text(
                      'Taille: ${mesure.taille ?? 'Non specifiee'}${mesure.commentaire != null && mesure.commentaire!.isNotEmpty ? ' - ${mesure.commentaire}' : ''}',
                    ),
                    trailing: Text(_formatDate(mesure.dateEnregistrement)),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Rendez-vous',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (rendezvous.isEmpty)
                const Text('Aucun rendez-vous')
              else
                ...rendezvous.map(
                  (rv) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(rv.description),
                    subtitle: Text(
                      '${_formatDateTime(rv.dateHeure)} - ${rv.statut}\nRappels: ${_reminderSummary(rv)}',
                    ),
                  ),
                ),
            ],
          ),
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
}

/// Widget affichant un compteur d'informations avec icône et label
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(
            '$label: $count',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
