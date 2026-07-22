import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/auth/presentation/providers/auth_session_provider.dart';
import 'features/clients/data/models/client_model.dart';
import 'features/clients/presentation/pages/clients_page.dart';
import 'features/commandes/data/models/commande_model.dart';
import 'features/commandes/presentation/pages/commandes_page.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';
import 'features/livraisons/data/models/livraison_model.dart';
import 'features/livraisons/presentation/pages/livraisons_page.dart';
import 'features/mesures/data/datasources/commande_mesure_local_datasource.dart';
import 'features/mesures/data/datasources/referentiel_local_datasource.dart';
import 'features/mesures/presentation/pages/mesures_page.dart';
import 'features/notifications/presentation/pages/notifications_page.dart';
import 'features/rendezvous/data/models/rendezvous_model.dart';
import 'features/rendezvous/presentation/pages/rendezvous_page.dart';
import 'features/notifications/presentation/providers/notification_providers.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'shared/services/appointment_reminder_service.dart';
import 'shared/services/local_auth_service.dart';

/// Point d'entrée de l'application TEL A.
/// Initialise les dépendances locales, les boîtes Hive et les rappels de rendez-vous.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    debugPrint('Initializing Hive...');
    await Hive.initFlutter();

    debugPrint('Registering adapters...');
    Hive.registerAdapter(ClientModelAdapter());
    Hive.registerAdapter(CommandeModelAdapter());
    Hive.registerAdapter(LivraisonModelAdapter());
    Hive.registerAdapter(RendezVousModelAdapter());

    debugPrint('Opening boxes...');
    await Hive.openBox<ClientModel>('clients_box')
        .timeout(const Duration(seconds: 5));
    await Hive.openBox<CommandeModel>('commandes_box')
        .timeout(const Duration(seconds: 5));
    await Hive.openBox<String>('couturiers')
        .timeout(const Duration(seconds: 5));
    await Hive.openBox<String>('session').timeout(const Duration(seconds: 5));
    await Hive.openBox<String>('settings').timeout(const Duration(seconds: 5));
    await Hive.openBox<Map>('mesures_box').timeout(const Duration(seconds: 5));
    // Boxes du référentiel de couture (mesures dynamiques par type de vêtement).
    await Hive.openBox<Map>(ReferentielLocalDataSourceImpl.mesuresBoxName)
        .timeout(const Duration(seconds: 5));
    await Hive.openBox<Map>(ReferentielLocalDataSourceImpl.coutureTypesBoxName)
        .timeout(const Duration(seconds: 5));
    await Hive.openBox<Map>(ReferentielLocalDataSourceImpl.tissusBoxName)
        .timeout(const Duration(seconds: 5));
    await Hive.openBox<Map>(ReferentielLocalDataSourceImpl.coutureMesuresBoxName)
        .timeout(const Duration(seconds: 5));
    await Hive.openBox<Map>(CommandeMesureLocalDataSourceImpl.boxName)
        .timeout(const Duration(seconds: 5));
    await Hive.openBox<LivraisonModel>('livraisons_box')
        .timeout(const Duration(seconds: 5));
    final rendezvousBox = await Hive.openBox<RendezVousModel>('rendezvous_box')
        .timeout(const Duration(seconds: 5));

    debugPrint('Seeding referentiel de couture...');
    await ReferentielLocalDataSourceImpl().seedDefaultsIfEmpty();

    await AppointmentReminderService.instance.initialize();

    debugPrint('Initializing default couturier...');
    await LocalAuthService.initializeDefaultCouturier();
    await AppointmentReminderService.instance.syncAllRendezVousReminders(
      rendezvousBox.values.map((model) => model.toEntity()),
    );

    debugPrint('Initialization complete, launching app...');
  } catch (e, stackTrace) {
    debugPrint('Initialization error: $e');
    debugPrint('Stack trace: $stackTrace');
  }

  runApp(const ProviderScope(child: TelaApp()));
}

class TelaApp extends ConsumerWidget {
  const TelaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TELA - Atelier couture',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const SessionGate(),
      routes: {
        '/auth': (context) => const AuthPage(),
        '/dashboard': (context) => const AppShell(),
        '/clients': (context) => const ClientsPage(),
            '/commandes': (context) => const CommandesPage(),
        '/mesures': (context) => const MesuresPage(),
        '/livraisons': (context) => const LivraisonsPage(),
        '/notifications': (context) => const NotificationsPage(),
        '/rendezvous': (context) => const RendezVousPage(),
        '/settings': (context) => const SettingsPage(),
      },
      // La navigation par nom de route permet d'accéder directement aux pages principales.
    );
  }
}

class SessionGate extends ConsumerWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    return session.isSignedIn ? const AppShell() : const AuthPage();
  }
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    DashboardPage(),
    ClientsPage(),
    CommandesPage(),
    MesuresPage(),
    RendezVousPage(),
  ];


  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TELA - Atelier couture'),
        elevation: 0,
        actions: [
          // Notification bell icon in the top app bar
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_outlined),
                onPressed: () {
                  Navigator.of(context).pushNamed('/notifications');
                },
              ),
              if (ref.watch(notificationsProvider).any((item) => !item.isRead))
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        width: 1.5,
                      ),
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      '${ref.watch(notificationsProvider).where((item) => !item.isRead).length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: kBottomNavigationBarHeight),
        child: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Accueil',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_outlined),
            activeIcon: Icon(Icons.people_alt),
            label: 'Clients',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Commandes',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.straighten_outlined),
            activeIcon: Icon(Icons.straighten),
            label: 'Mesures',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.event_available_outlined),
            activeIcon: Icon(Icons.event_available),
            label: 'Rendez-vous',
          ),
        ],
      ),
    );
  }
}
