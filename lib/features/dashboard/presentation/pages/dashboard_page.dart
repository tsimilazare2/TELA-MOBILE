import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tela/core/theme/app_theme.dart';

import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../clients/domain/entities/client.dart';
import '../../../clients/presentation/pages/clients_page.dart';
import '../../../clients/presentation/providers/client_providers.dart';
import '../../../clients/presentation/widgets/client_form.dart';
import '../../../commandes/domain/entities/commande.dart';
import '../../../commandes/presentation/pages/commandes_page.dart';
import '../../../commandes/presentation/providers/commande_providers.dart';
import '../../../mesures/presentation/pages/mesures_page.dart';
import '../../../livraisons/presentation/pages/livraisons_page.dart';
import '../../../rendezvous/presentation/pages/rendezvous_page.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  void _showNewClientDialog() {
    showDialog(
      context: context,
      builder: (ctx) => ClientFormDialog(
        onSave: (nom, telephone, adresse) {
          final newClient = createNewClient(
            nom: nom,
            telephone: telephone,
            adresse: adresse,
          );
          ref.read(addClientProvider(newClient));
        },
      ),
    );
  }

  void _onMenuSelected(String value) async {
    switch (value) {
      case 'login':
        await Navigator.pushNamed(context, '/auth');
        break;
      case 'logout':
        await ref.read(authSessionProvider.notifier).signOut();
        break;
      case 'settings':
        if (!mounted) return;
        Navigator.of(context).pushNamed('/settings');
        break;
      case 'about':
        if (!mounted) return;
        showAboutDialog(
          context: context,
          applicationName: 'TELA',
          applicationVersion: '1.0',
          applicationLegalese: 'Atelier de couture',
          children: [
            const SizedBox(height: 16),
            Text(
              'Gestion des clients et des commandes pour votre atelier.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final clientsAsync = ref.watch(clientsListProvider);
    final commandesAsync = ref.watch(commandesListProvider);

    final clients = clientsAsync.when(
      data: (d) => d,
      loading: () => const <Client>[],
      error: (_, __) => const <Client>[],
    );
    final commandes = commandesAsync.when(
      data: (d) => d,
      loading: () => const <Commande>[],
      error: (_, __) => const <Commande>[],
    );
    final loading = clientsAsync.isLoading || commandesAsync.isLoading;

    final ongoing = commandes
        .where((c) =>
            c.statut == CommandeStatut.enregistree ||
            c.statut == CommandeStatut.enCours)
        .length;
    final completed = commandes
        .where((c) =>
            c.statut == CommandeStatut.terminee ||
            c.statut == CommandeStatut.livree)
        .length;
    final revenue = commandes
        .where((c) =>
            c.statut == CommandeStatut.terminee ||
            c.statut == CommandeStatut.livree)
        .fold<int>(0, (sum, c) => sum + c.prix);

    final session = ref.watch(authSessionProvider);
    final signedIn = session.isSignedIn;
    final greeting = !signedIn
        ? 'Invité'
        : (session.couturierNom ?? session.email ?? 'Utilisateur');

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 138,
            pinned: true,
            stretch: true,
            backgroundColor: AppTheme.secondaryColor,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
              title: Text(
                'TELA',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.secondaryColor,
                      AppTheme.secondaryColor.withValues(alpha: 0.85),
                      const Color(0xFF1565C0),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 52),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Atelier couture',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'Compte et options',
                icon: const Icon(Icons.account_circle_outlined),
                onSelected: _onMenuSelected,
                itemBuilder: (context) => [
                  if (!signedIn)
                    const PopupMenuItem(
                      value: 'login',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.login),
                        title: Text('Se connecter'),
                      ),
                    ),
                  if (signedIn)
                    const PopupMenuItem(
                      value: 'logout',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.logout),
                        title: Text('Se déconnecter'),
                      ),
                    ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'settings',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.settings_outlined),
                      title: Text('Paramètres'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'about',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.info_outline),
                      title: Text('À propos'),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _WelcomeCard(
                    greeting: greeting,
                    signedIn: signedIn,
                    accent: cs,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Text(
                        'Indicateurs',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (loading)
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.secondaryColor,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final cross = w > 520 ? 4 : 2;
                      return GridView.count(
                        crossAxisCount: cross,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: cross == 4 ? 1.35 : 1.15,
                        children: [
                          _MetricTile(
                            label: 'Clients',
                            value: '${clients.length}',
                            icon: Icons.people_alt_outlined,
                            color: const Color(0xFF1565C0),
                          ),
                          _MetricTile(
                            label: 'En cours',
                            value: '$ongoing',
                            icon: Icons.pending_actions_outlined,
                            color: const Color(0xFFEF6C00),
                          ),
                          _MetricTile(
                            label: 'Terminées',
                            value: '$completed',
                            icon: Icons.check_circle_outline,
                            color: const Color(0xFF2E7D32),
                          ),
                          _MetricTile(
                            label: 'Revenus',
                            value: '$revenue FCFA',
                            icon: Icons.payments_outlined,
                            color: const Color(0xFF6A1B9A),
                            compactValue: true,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Actions rapides',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Ordre des actions rapides demandé par l'application :
                  // nouveau client, liste des clients, commandes, mesures, rendez-vous, livraisons.
                  _ActionCard(
                    icon: Icons.person_add_alt_1_rounded,
                    title: 'Nouveau client',
                    subtitle: 'Enregistrer un client (nom, téléphone, adresse)',
                    color: AppTheme.primaryColor,
                    onTap: _showNewClientDialog,
                  ),
                  const SizedBox(height: 12),
                  _ActionCard(
                    icon: Icons.groups_2_outlined,
                    title: 'Liste des clients',
                    subtitle: 'Voir, modifier ou supprimer un client',
                    color: AppTheme.secondaryColor,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ClientsPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionCard(
                    icon: Icons.receipt_long_outlined,
                    title: 'Commandes',
                    subtitle: 'Suivi des commandes de couture',
                    color: const Color(0xFF00897B),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CommandesPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionCard(
                    icon: Icons.straighten_outlined,
                    title: 'Mesures',
                    subtitle: 'Enregistrer et suivre les mesures de commande',
                    color: const Color(0xFF5E35B1),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MesuresPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionCard(
                    icon: Icons.event_available_outlined,
                    title: 'Rendez-vous',
                    subtitle: 'Planification des rendez-vous clients',
                    color: const Color(0xFFAB47BC),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RendezVousPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionCard(
                    icon: Icons.local_shipping_outlined,
                    title: 'Livraisons',
                    subtitle: 'Suivi des livraisons de commandes',
                    color: const Color(0xFF8D6E63),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LivraisonsPage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.greeting,
    required this.signedIn,
    required this.accent,
  });

  final String greeting;
  final bool signedIn;
  final ColorScheme accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = greeting.isNotEmpty ? greeting[0].toUpperCase() : '?';

    return Material(
      elevation: 2,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              accent.surfaceContainerHighest.withValues(alpha: 0.35),
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: AppTheme.onPrimary,
              child: Text(
                initial,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bienvenue',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.grey.shade600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    greeting,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        signedIn
                            ? Icons.verified_user_outlined
                            : Icons.lock_open_outlined,
                        size: 16,
                        color: signedIn
                            ? Colors.green.shade700
                            : Colors.grey.shade600,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        signedIn ? 'Session active' : 'Mode invité',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.compactValue = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool compactValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      color: color.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 26),
            const Spacer(),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: compactValue ? 15 : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 1,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: theme.colorScheme.surface,
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
