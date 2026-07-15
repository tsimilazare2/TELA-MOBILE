import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../shared/services/appointment_reminder_service.dart';
import '../../../../shared/services/local_auth_service.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../clients/presentation/providers/client_providers.dart';
import '../../data/datasources/rendezvous_local_datasource.dart';
import '../../data/repositories/rendezvous_repository_impl.dart';
import '../../domain/entities/rendezvous.dart';

final rendezvousLocalDataSourceProvider = Provider<RendezVousLocalDataSource>(
  (ref) => RendezVousLocalDataSourceImpl(),
);

final rendezvousRepositoryProvider = Provider<RendezVousRepository>((ref) {
  return RendezVousRepositoryImpl(
    localDataSource: ref.watch(rendezvousLocalDataSourceProvider),
    clientRepository: ref.watch(clientRepositoryProvider),
  );
});

final rendezvousListProvider = FutureProvider<List<RendezVous>>((ref) async {
  final repo = ref.watch(rendezvousRepositoryProvider);
  final session = ref.watch(authSessionProvider);
  final couturierId = session.couturierId;
  if (couturierId == null || couturierId.isEmpty) {
    debugPrint('No couturier ID available, returning empty rendez-vous list');
    return [];
  }
  return repo.getRendezVousByCouturierId(couturierId);
});

final addRendezVousProvider = FutureProvider.family<void, RendezVous>(
  (ref, rendezvous) async {
    final repo = ref.watch(rendezvousRepositoryProvider);
    await repo.addRendezVous(rendezvous);
    final couturierId = LocalAuthService.currentCouturierId;
    if (couturierId != null && couturierId.isNotEmpty) {
      final allRendezVous = await repo.getRendezVousByCouturierId(couturierId);
      await AppointmentReminderService.instance
          .syncAllRendezVousReminders(allRendezVous);
    }
    ref.invalidate(rendezvousListProvider);
  },
);

final updateRendezVousProvider = FutureProvider.family<void, RendezVous>(
  (ref, rendezvous) async {
    final repo = ref.watch(rendezvousRepositoryProvider);
    await repo.updateRendezVous(rendezvous);
    final couturierId = LocalAuthService.currentCouturierId;
    if (couturierId != null && couturierId.isNotEmpty) {
      final allRendezVous = await repo.getRendezVousByCouturierId(couturierId);
      await AppointmentReminderService.instance
          .syncAllRendezVousReminders(allRendezVous);
    }
    ref.invalidate(rendezvousListProvider);
  },
);

final deleteRendezVousProvider = FutureProvider.family<void, String>(
  (ref, id) async {
    final repo = ref.watch(rendezvousRepositoryProvider);
    await repo.deleteRendezVous(id);
    final couturierId = LocalAuthService.currentCouturierId;
    if (couturierId != null && couturierId.isNotEmpty) {
      final allRendezVous = await repo.getRendezVousByCouturierId(couturierId);
      await AppointmentReminderService.instance
          .syncAllRendezVousReminders(allRendezVous);
    }
    ref.invalidate(rendezvousListProvider);
  },
);

final rendezvousByIdProvider = FutureProvider.family<RendezVous?, String>(
  (ref, id) async {
    final rendezvous = await ref.watch(rendezvousListProvider.future);
    return rendezvous.where((item) => item.id == id).firstOrNull;
  },
);

RendezVous createNewRendezVous({
  required String couturierId,
  required String clientId,
  required String clientNom,
  required DateTime dateHeure,
  required String description,
  String statut = 'planifie',
  String? notes,
  List<int> reminderDaysBefore = const <int>[],
  int? reminderHour,
  int? reminderMinute,
}) {
  return RendezVous(
    id: const Uuid().v4(),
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
    dateEnregistrement: DateTime.now(),
  );
}
