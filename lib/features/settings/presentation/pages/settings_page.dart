import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tela/core/theme/theme_provider.dart';
import '../providers/notification_settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSound = ref.watch(notificationSoundProvider);
    final themeMode = ref.watch(themeProvider);
    final theme = Theme.of(context);
    final isCustomSound = !notificationSoundOptions.contains(selectedSound);
    final currentSoundLabel = isCustomSound
        ? _displaySoundLabel(selectedSound)
        : selectedSound;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Apparence',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Mode sombre'),
                    subtitle: const Text('Basculer entre thème clair et sombre'),
                    value: themeMode == ThemeMode.dark,
                    onChanged: (value) {
                      final themeNotifier = ref.read(themeProvider.notifier);
                      if (value) {
                        themeNotifier.setDarkTheme();
                      } else {
                        themeNotifier.setLightTheme();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Notification sounds section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifications',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: isCustomSound ? null : selectedSound,
                    decoration: InputDecoration(
                      labelText: 'Son de notification',
                      helperText: isCustomSound
                          ? 'Fichier audio importé depuis l appareil'
                          : 'Choisissez le ton des alertes',
                    ),
                    items: notificationSoundOptions
                        .map(
                          (sound) => DropdownMenuItem(
                            value: sound,
                            child: Text(sound),
                          ),
                        )
                        .toList(),
                    onChanged: (value) async {
                      if (value == null) return;
                      await ref
                          .read(notificationSoundProvider.notifier)
                          .setSound(value);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Son de notification: $value'),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.music_note),
                    label: const Text('Importer un son depuis l appareil'),
                    onPressed: () => _pickCustomSound(context, ref),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sélection actuelle : $currentSoundLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Data Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Données',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    title: const Text('Exporter les données'),
                    subtitle: const Text('Sauvegarder vos clients et commandes'),
                    leading: const Icon(Icons.download),
                    onTap: () {
                      // TODO: Implement export
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Export bientôt disponible')),
                      );
                    },
                  ),
                  ListTile(
                    title: const Text('Importer les données'),
                    subtitle: const Text('Restaurer depuis une sauvegarde'),
                    leading: const Icon(Icons.upload),
                    onTap: () {
                      // TODO: Implement import
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Import bientôt disponible')),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('Effacer toutes les données'),
                    subtitle: const Text('Supprimer définitivement toutes les données'),
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Confirmer la suppression'),
                          content: const Text(
                            'Cette action supprimera définitivement tous les clients, commandes et mesures. Cette action est irréversible.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Annuler'),
                            ),
                            TextButton(
                              onPressed: () {
                                // TODO: Implement clear all data
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Suppression bientôt disponible')),
                                );
                              },
                              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // About Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'À propos',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const ListTile(
                    title: Text('Version'),
                    subtitle: Text('1.0.0'),
                  ),
                  const ListTile(
                    title: Text('Développeur'),
                    subtitle: Text('Équipe Mainto Studio'),
                  ),
                  ListTile(
                    title: const Text('Licence'),
                    subtitle: const Text('Propriétaire'),
                    onTap: () {
                      // TODO: Show license
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCustomSound(BuildContext context, WidgetRef ref) async {
    // Permet à l'utilisateur de choisir un fichier audio depuis l'appareil.
    final audioFile = await openFile(
      acceptedTypeGroups: const <XTypeGroup>[
        XTypeGroup(
          label: 'Audio',
          extensions: ['mp3', 'wav', 'aac', 'm4a', 'ogg'],
        ),
      ],
    );

    if (audioFile == null) {
      return;
    }

    final path = audioFile.path;
    if (path.isEmpty) {
      return;
    }

    await ref.read(notificationSoundProvider.notifier).setSound(path);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Son importé : ${_displaySoundLabel(path)}'),
        ),
      );
    }
  }

  String _displaySoundLabel(String soundPath) {
    // Affiche seulement le nom du fichier pour un son importé depuis l'appareil.
    final parts = soundPath.split(RegExp(r'[\\/]+'));
    return parts.isNotEmpty ? parts.last : soundPath;
  }
}
