import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/services/local_auth_service.dart';
import '../../domain/entities/rendezvous.dart';
import '../providers/rendezvous_providers.dart';
import '../widgets/rendezvous_form.dart';

/// Page principale de gestion des rendez-vous.
/// Permet de planifier, rechercher, modifier et supprimer les rendez-vous clients.
class RendezVousPage extends ConsumerStatefulWidget {
  const RendezVousPage({super.key});

  @override
  ConsumerState<RendezVousPage> createState() => _RendezVousPageState();
}

class _RendezVousPageState extends ConsumerState<RendezVousPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rendezvousAsync = ref.watch(rendezvousListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des rendez-vous'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un rendez-vous...',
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
        tooltip: 'Nouveau rendez-vous',
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (_) => RendezVousFormDialog(
              onSave: (
                clientId,
                clientNom,
                dateHeure,
                description,
                statut,
                notes,
                reminderDaysBefore,
                reminderHour,
                reminderMinute,
              ) async {
                final couturierId = LocalAuthService.currentCouturierId ?? '';
                final newRendezVous = createNewRendezVous(
                  couturierId: couturierId,
                  clientId: clientId,
                  clientNom: clientNom,
                  dateHeure: dateHeure,
                  description: description,
                  statut: statut,
                  notes: notes,
                  reminderDaysBefore: reminderDaysBefore,
                  reminderHour: reminderHour,
                  reminderMinute: reminderMinute,
                );
                await ref.read(addRendezVousProvider(newRendezVous).future);
              },
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: rendezvousAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
        data: (rendezvous) {
          final filteredRendezvous = rendezvous.where((rv) {
            if (_searchQuery.isEmpty) {
              return true;
            }
            return rv.clientNom.toLowerCase().contains(_searchQuery) ||
                rv.description.toLowerCase().contains(_searchQuery) ||
                rv.statut.toLowerCase().contains(_searchQuery) ||
                (rv.notes?.toLowerCase().contains(_searchQuery) ?? false);
          }).toList()
            ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));

          if (filteredRendezvous.isEmpty) {
            return Center(
              child: Text(
                _searchQuery.isEmpty
                    ? 'Aucun rendez-vous enregistre'
                    : 'Aucun rendez-vous trouve',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filteredRendezvous.length,
            itemBuilder: (context, index) {
              final rv = filteredRendezvous[index];
              return GestureDetector(
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => RendezVousDetailsDialog(rendezvous: rv),
                  );
                },
                child: RendezVousListTile(
                  rendezvous: rv,
                  onEdit: () {
                    showDialog<void>(
                      context: context,
                      builder: (_) => RendezVousFormDialog(
                        initialRendezVous: rv,
                        onSave: (
                          clientId,
                          clientNom,
                          dateHeure,
                          description,
                          statut,
                          notes,
                          reminderDaysBefore,
                          reminderHour,
                          reminderMinute,
                        ) async {
                          final updatedRv = rv.copyWith(
                            clientId: clientId,
                            clientNom: clientNom,
                            dateHeure: dateHeure,
                            description: description,
                            statut: statut,
                            notes: notes,
                            reminderDaysBefore: reminderDaysBefore,
                            reminderHour: reminderHour,
                            reminderMinute: reminderMinute,
                          );
                          await ref
                              .read(updateRendezVousProvider(updatedRv).future);
                        },
                      ),
                    );
                  },
                  onDelete: () {
                    ref.read(deleteRendezVousProvider(rv.id).future);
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

class RendezVousListTile extends StatelessWidget {
  final RendezVous rendezvous;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RendezVousListTile({
    required this.rendezvous,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'planifie':
        return 'Planifié';
      case 'confirme':
        return 'Confirmé';
      case 'annule':
        return 'Annulé';
      case 'termine':
        return 'Terminé';
      default:
        return statut;
    }
  }

  Color _getStatutColor() {
    switch (rendezvous.statut.toLowerCase()) {
      case 'planifie':
        return Colors.blue;
      case 'confirme':
        return Colors.green;
      case 'annule':
        return Colors.red;
      case 'termine':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusIcon() {
    switch (rendezvous.statut.toLowerCase()) {
      case 'planifie':
        return '📅';
      case 'confirme':
        return '✓';
      case 'annule':
        return '✗';
      case 'termine':
        return '✓✓';
      default:
        return '•';
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatutColor();
    final isUpcoming = rendezvous.dateHeure.isAfter(DateTime.now());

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
                        rendezvous.clientNom,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        rendezvous.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                    _getStatutLabel(rendezvous.statut),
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
              children: [
                Icon(
                  Icons.schedule,
                  size: 14,
                  color: isUpcoming ? Colors.orange : Colors.grey.shade600,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${rendezvous.dateHeure.day.toString().padLeft(2, '0')}/${rendezvous.dateHeure.month.toString().padLeft(2, '0')}/${rendezvous.dateHeure.year} à ${rendezvous.dateHeure.hour.toString().padLeft(2, '0')}:${rendezvous.dateHeure.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isUpcoming ? Colors.orange : Colors.grey.shade600,
                      fontWeight: isUpcoming ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (rendezvous.reminderDaysBefore.isNotEmpty)
                  Text(
                    '🔔 Rappel configuré',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.blue.shade700,
                      fontSize: 10,
                    ),
                  )
                else
                  Text(
                    'Pas de rappel',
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

  String _formatReminderSummary(RendezVous rendezvous) {
    if (rendezvous.reminderDaysBefore.isEmpty) {
      return 'Aucun rappel';
    }

    final reminderLabels = rendezvous.reminderDaysBefore.map((daysBefore) {
      if (daysBefore == 7) {
        return '1 semaine';
      }
      if (daysBefore == 1) {
        return '1 jour';
      }
      return '$daysBefore jours';
    }).join(', ');

    final reminderTime =
        '${(rendezvous.reminderHour ?? rendezvous.dateHeure.hour).toString().padLeft(2, '0')}:${(rendezvous.reminderMinute ?? rendezvous.dateHeure.minute).toString().padLeft(2, '0')}';
    return '🔔 Rappels: $reminderLabels à $reminderTime';
  }
}

class RendezVousDetailsDialog extends StatelessWidget {
  final RendezVous rendezvous;

  const RendezVousDetailsDialog({
    required this.rendezvous,
    super.key,
  });

  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'planifie':
        return 'Planifié';
      case 'confirme':
        return 'Confirmé';
      case 'annule':
        return 'Annulé';
      case 'termine':
        return 'Terminé';
      default:
        return statut;
    }
  }

  String _formatReminderSummary(RendezVous rendezvous) {
    if (rendezvous.reminderDaysBefore.isEmpty) {
      return 'Aucun rappel défini';
    }

    final reminderLabels = rendezvous.reminderDaysBefore.map((daysBefore) {
      if (daysBefore == 7) {
        return '1 semaine';
      }
      if (daysBefore == 1) {
        return '1 jour';
      }
      return '$daysBefore jours';
    }).join(', ');

    final reminderTime =
        '${(rendezvous.reminderHour ?? rendezvous.dateHeure.hour).toString().padLeft(2, '0')}:${(rendezvous.reminderMinute ?? rendezvous.dateHeure.minute).toString().padLeft(2, '0')}';
    return '$reminderLabels à $reminderTime';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Rendez-vous - ${rendezvous.clientNom}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(label: 'Client:', value: rendezvous.clientNom),
            _DetailRow(label: 'Description:', value: rendezvous.description),
            _DetailRow(
              label: 'Date et heure:',
              value: '${rendezvous.dateHeure.day.toString().padLeft(2, '0')}/${rendezvous.dateHeure.month.toString().padLeft(2, '0')}/${rendezvous.dateHeure.year} à ${rendezvous.dateHeure.hour.toString().padLeft(2, '0')}:${rendezvous.dateHeure.minute.toString().padLeft(2, '0')}',
            ),
            _DetailRow(label: 'Statut:', value: _getStatutLabel(rendezvous.statut)),
            _DetailRow(
              label: 'Rappels:',
              value: _formatReminderSummary(rendezvous),
            ),
            if (rendezvous.notes != null && rendezvous.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Notes:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Text(rendezvous.notes!),
            ],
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
