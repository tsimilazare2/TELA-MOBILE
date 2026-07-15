import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../clients/domain/entities/client.dart';
import '../../../clients/data/datasources/client_local_datasource.dart';
import '../../../clients/data/repositories/client_repository_impl.dart';
import '../../../clients/domain/repositories/client_repository.dart';
import '../../../../shared/services/local_auth_service.dart';

// Datasources
final clientLocalDataSourceProvider = Provider<ClientLocalDataSource>((ref) {
  return ClientLocalDataSourceImpl();
});

// Repository
final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  return ClientRepositoryImpl(
    localDataSource: ref.watch(clientLocalDataSourceProvider),
  );
});

// Usecases / State Management
final clientsListProvider = FutureProvider<List<Client>>((ref) async {
  final repo = ref.watch(clientRepositoryProvider);
  final session = ref.watch(authSessionProvider);
  final couturierId = session.couturierId;
  debugPrint(
      'Client provider - couturierId: "$couturierId", user: ${session.email}');
  if (couturierId == null || couturierId.isEmpty) {
    debugPrint('⚠️ No couturier ID available, returning empty list');
    return [];
  }
  final clients = await repo.getClientsByCouturier(couturierId);
  debugPrint(
      '📋 Returning ${clients.length} clients for couturier: $couturierId');
  return clients;
});

final addClientProvider =
    FutureProvider.family<void, Client>((ref, client) async {
  final repo = ref.watch(clientRepositoryProvider);
  await repo.addClient(client);
  ref.invalidate(clientsListProvider);
});

final updateClientProvider =
    FutureProvider.family<void, Client>((ref, client) async {
  final repo = ref.watch(clientRepositoryProvider);
  await repo.updateClient(client);
  ref.invalidate(clientsListProvider);
});

final deleteClientProvider =
    FutureProvider.family<void, String>((ref, clientId) async {
  final repo = ref.watch(clientRepositoryProvider);
  await repo.deleteClient(clientId);
  ref.invalidate(clientsListProvider);
});

final clientByIdProvider =
    FutureProvider.family<Client?, String>((ref, id) async {
  final clients = await ref.watch(clientsListProvider.future);
  return clients.where((c) => c.id == id).firstOrNull;
});

// Helper para crear un Client con ID generado
Client createNewClient({
  required String nom,
  required String telephone,
  required String adresse,
}) {
  final couturierId = LocalAuthService.currentCouturierId ?? '';
  debugPrint(
      '🆔 Creating client with couturierId: "$couturierId" for user: ${LocalAuthService.currentUser}');
  return Client(
    id: const Uuid().v4(),
    couturierId: couturierId,
    nom: nom,
    telephone: telephone,
    adresse: adresse,
    dateEnregistrement: DateTime.now(),
  );
}
