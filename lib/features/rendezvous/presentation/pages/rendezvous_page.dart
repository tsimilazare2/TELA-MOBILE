import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/compact_badge.dart';
import '../../../../core/widgets/compact_list_card.dart';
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

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatutColor();
    final isUpcoming = rendezvous.dateHeure.isAfter(DateTime.now());

    return CompactListCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: statusColor.withOpacity(0.12),
            child: Icon(Icons.event_available_outlined, color: statusColor),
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
                        rendezvous.clientNom,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    CompactBadge(
                      label: _getStatutLabel(rendezvous.statut),
                      icon: Icons.verified_outlined,
                      backgroundColor: statusColor.withOpacity(0.10),
                      foregroundColor: statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  rendezvous.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CompactBadge(
                      label:
                          '${rendezvous.dateHeure.day.toString().padLeft(2, '0')}/${rendezvous.dateHeure.month.toString().padLeft(2, '0')}/${rendezvous.dateHeure.year} • ${rendezvous.dateHeure.hour.toString().padLeft(2, '0')}:${rendezvous.dateHeure.minute.toString().padLeft(2, '0')}',
                      icon: Icons.schedule_outlined,
                      backgroundColor: isUpcoming
                          ? Colors.orange.withOpacity(0.10)
                          : Colors.grey.withOpacity(0.10),
                      foregroundColor:
                          isUpcoming ? Colors.orange : Colors.grey.shade700,
                    ),
                    if (rendezvous.reminderDaysBefore.isNotEmpty)
                      CompactBadge(
                        label: _formatReminderSummary(rendezvous),
                        icon: Icons.notifications_active_outlined,
                        backgroundColor: Colors.blue.withOpacity(0.10),
                        foregroundColor: Colors.blue,
                      )
                    else
                      CompactBadge(
                        label: 'Pas de rappel',
                        icon: Icons.notifications_off_outlined,
                        backgroundColor: Colors.grey.withOpacity(0.10),
                        foregroundColor: Colors.grey.shade700,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Créé le ${_formatDate(rendezvous.dateEnregistrement)}',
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
                            leading: Icon(Icons.delete_outline, color: Colors.red),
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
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

    return '$reminderLabels à $reminderTime';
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
        return 'PlanifiÃ©';
      case 'confirme':
        return 'ConfirmÃ©';
      case 'annule':
        return 'AnnulÃ©';
      case 'termine':
        return 'TerminÃ©';
      default:
        return statut;
    }
  }

  String _formatReminderSummary(RendezVous rendezvous) {
    if (rendezvous.reminderDaysBefore.isEmpty) {
      return 'Aucun rappel dÃ©fini';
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
    return '$reminderLabels Ã  $reminderTime';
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
              value: '${rendezvous.dateHeure.day.toString().padLeft(2, '0')}/${rendezvous.dateHeure.month.toString().padLeft(2, '0')}/${rendezvous.dateHeure.year} Ã  ${rendezvous.dateHeure.hour.toString().padLeft(2, '0')}:${rendezvous.dateHeure.minute.toString().padLeft(2, '0')}',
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
