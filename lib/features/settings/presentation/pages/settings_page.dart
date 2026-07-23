import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tela/core/theme/theme_provider.dart';
import 'package:tela/core/widgets/compact_badge.dart';
import 'package:tela/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tela/features/couturier/domain/entities/couturier.dart';
import 'package:tela/features/settings/presentation/widgets/account_edit_dialog.dart';
import 'package:tela/shared/services/local_auth_service.dart';

import '../providers/notification_settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedSound = ref.watch(notificationSoundProvider);
    final themeMode = ref.watch(themeProvider);
    final session = ref.watch(authSessionProvider);
    final currentCouturier = LocalAuthService.currentCouturier;
    final isCustomSound = !notificationSoundOptions.contains(selectedSound);
    final currentSoundLabel =
        isCustomSound ? _displaySoundLabel(selectedSound) : selectedSound;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAccountCard(
            context: context,
            ref: ref,
            session: session,
            couturier: currentCouturier,
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            context,
            title: 'Apparence',
            subtitle: 'Un affichage simple et confortable au quotidien',
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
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
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            context,
            title: 'Notifications',
            subtitle: 'Choisissez un son discret et facile à reconnaître',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  isDense: true,
                  initialValue: isCustomSound ? null : selectedSound,
                  decoration: InputDecoration(
                    labelText: 'Son de notification',
                    helperText: isCustomSound
                        ? 'Fichier audio importé depuis l’appareil'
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
                        SnackBar(content: Text('Son de notification: $value')),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.music_note),
                  label: const Text('Choisir un son personnalisé'),
                  onPressed: () => _pickCustomSound(context, ref),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sélection actuelle : $currentSoundLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            context,
            title: 'Données',
            subtitle: 'Gardez le contrôle sur vos sauvegardes locales',
            child: Column(
              children: [
                _buildActionTile(
                  context,
                  icon: Icons.download_outlined,
                  title: 'Exporter les données',
                  subtitle: 'Sauvegarder vos clients et commandes',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Export bientôt disponible'),
                      ),
                    );
                  },
                ),
                _buildActionTile(
                  context,
                  icon: Icons.upload_outlined,
                  title: 'Importer les données',
                  subtitle: 'Restaurer depuis une sauvegarde',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Import bientôt disponible'),
                      ),
                    );
                  },
                ),
                _buildActionTile(
                  context,
                  icon: Icons.delete_forever_outlined,
                  title: 'Effacer toutes les données',
                  subtitle: 'Suppression définitive de toutes les données',
                  iconColor: Colors.red,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Confirmer la suppression'),
                        content: const Text(
                          'Cette action supprimera définitivement tous les clients, commandes et mesures. Elle est irréversible.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Suppression bientôt disponible'),
                                ),
                              );
                            },
                            child: const Text(
                              'Supprimer',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            context,
            title: 'À propos',
            subtitle: 'Informations rapides sur l’application',
            child: Column(
              children: [
                _buildInfoTile(
                  context,
                  title: 'Version',
                  subtitle: '1.0.0',
                  icon: Icons.info_outline,
                ),
                _buildInfoTile(
                  context,
                  title: 'Développeur',
                  subtitle: 'Équipe Mainto Studio',
                  icon: Icons.groups_outlined,
                ),
                _buildInfoTile(
                  context,
                  title: 'Licence',
                  subtitle: 'Propriétaire',
                  icon: Icons.description_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard({
    required BuildContext context,
    required WidgetRef ref,
    required AuthSessionState session,
    required Couturier? couturier,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSignedIn = session.isSignedIn;
    final displayName = couturier?.nom ?? session.couturierNom ?? 'Compte couturier';
    final displayEmail = couturier?.email ?? session.email ?? 'Aucun compte connecté';
    final displayPhone = couturier?.telephone ?? 'Téléphone non renseigné';
    final avatarLabel = _avatarLabel(displayName, displayEmail);

    return Card(
      elevation: 0,
      color: colorScheme.primary.withOpacity(theme.brightness == Brightness.dark ? 0.10 : 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colorScheme.primary.withOpacity(0.14),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colorScheme.primary.withOpacity(0.14),
                  child: Text(
                    avatarLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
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
                              displayName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          CompactBadge(
                            label: isSignedIn ? 'Actif' : 'Déconnecté',
                            icon: isSignedIn
                                ? Icons.verified_outlined
                                : Icons.logout_outlined,
                            backgroundColor: isSignedIn
                                ? Colors.green.withOpacity(0.10)
                                : Colors.grey.withOpacity(0.10),
                            foregroundColor:
                                isSignedIn ? Colors.green : Colors.grey,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayEmail,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayPhone,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CompactBadge(
                  label: 'Compte local',
                  icon: Icons.lock_outline,
                  backgroundColor: colorScheme.secondary.withOpacity(0.10),
                  foregroundColor: colorScheme.secondary,
                ),
                if (session.couturierId != null)
                  CompactBadge(
                    label: 'ID prêt',
                    icon: Icons.numbers_outlined,
                    backgroundColor: colorScheme.primary.withOpacity(0.08),
                    foregroundColor: colorScheme.primary,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: isSignedIn
                      ? () => _openAccountEditor(context, ref)
                      : () => Navigator.of(context).pushNamed('/auth'),
                  icon: Icon(isSignedIn ? Icons.edit_outlined : Icons.login),
                  label: Text(isSignedIn ? 'Modifier le compte' : 'Se connecter'),
                ),
                if (isSignedIn)
                  TextButton.icon(
                    onPressed: () => _confirmLogout(context, ref),
                    icon: const Icon(Icons.logout),
                    label: const Text('Se déconnecter'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      leading: Icon(icon, color: iconColor ?? theme.colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Future<void> _openAccountEditor(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final couturier = LocalAuthService.currentCouturier;
    if (couturier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun compte connecté')),
      );
      return;
    }

    final result = await showDialog<AccountUpdateData>(
      context: context,
      builder: (_) => AccountEditDialog(
        initialNom: couturier.nom,
        initialEmail: couturier.email,
        initialTelephone: couturier.telephone,
      ),
    );

    if (result == null) return;

    try {
      await ref.read(authSessionProvider.notifier).updateProfile(
            nom: result.nom,
            email: result.email,
            telephone: result.telephone,
            motDePasse: result.motDePasse,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compte mis à jour avec succès')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_readableError(e))),
      );
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Se déconnecter'),
        content: const Text(
          'Voulez-vous vraiment fermer la session du compte actuel ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Déconnecter',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref.read(authSessionProvider.notifier).signOut();
  }

  Future<void> _pickCustomSound(BuildContext context, WidgetRef ref) async {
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
    final parts = soundPath.split(RegExp(r'[\\/]+'));
    return parts.isNotEmpty ? parts.last : soundPath;
  }

  String _avatarLabel(String name, String email) {
    final trimmedName = name.trim();
    if (trimmedName.isNotEmpty) {
      return String.fromCharCode(trimmedName.runes.first).toUpperCase();
    }

    final trimmedEmail = email.trim();
    if (trimmedEmail.isNotEmpty) {
      return String.fromCharCode(trimmedEmail.runes.first).toUpperCase();
    }

    return 'T';
  }

  String _readableError(Object error) {
    return error.toString().replaceAll('Exception: ', '');
  }
}
