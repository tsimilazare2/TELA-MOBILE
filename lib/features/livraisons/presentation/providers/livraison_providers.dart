import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/entities/livraison.dart';
import '../../../commandes/domain/repositories/commande_repository.dart';
import '../../data/datasources/livraison_local_datasource.dart';
import '../../data/repositories/livraison_repository_impl.dart';
import '../../../commandes/presentation/providers/commande_providers.dart';
import '../../../../shared/services/local_auth_service.dart';

final livraisonLocalDataSourceProvider =
    Provider<LivraisonLocalDataSource>((ref) {
  return LivraisonLocalDataSourceImpl();
});

final livraisonRepositoryProvider = Provider<LivraisonRepository>((ref) {
  return LivraisonRepositoryImpl(
    localDataSource: ref.watch(livraisonLocalDataSourceProvider),
    commandeRepository: ref.watch(commandeRepositoryProvider),
  );
});

final livraisonsListProvider = FutureProvider<List<Livraison>>((ref) async {
  final repo = ref.watch(livraisonRepositoryProvider);
  final session = ref.watch(authSessionProvider);
  final couturierId = session.couturierId;
  if (couturierId == null || couturierId.isEmpty) {
    debugPrint('⚠️ No couturier ID available, returning empty list');
    return [];
  }
  return repo.getLivraisonsByCouturierId(couturierId);
});

final addLivraisonProvider =
    FutureProvider.family<void, Livraison>((ref, livraison) async {
  final repo = ref.watch(livraisonRepositoryProvider);
  await repo.addLivraison(livraison);
  ref.invalidate(livraisonsListProvider);
});

final updateLivraisonProvider =
    FutureProvider.family<void, Livraison>((ref, livraison) async {
  final repo = ref.watch(livraisonRepositoryProvider);
  await repo.updateLivraison(livraison);
  ref.invalidate(livraisonsListProvider);
});

final deleteLivraisonProvider =
    FutureProvider.family<void, String>((ref, id) async {
  final repo = ref.watch(livraisonRepositoryProvider);
  await repo.deleteLivraison(id);
  ref.invalidate(livraisonsListProvider);
});

final livraisonByIdProvider =
    FutureProvider.family<Livraison?, String>((ref, id) async {
  final livraisons = await ref.watch(livraisonsListProvider.future);
  return livraisons.where((l) => l.id == id).firstOrNull;
});

Livraison createNewLivraison({
  required String couturierId,
  required String commandeId,
  required String clientNom,
  required DateTime dateLivraison,
  String statut = 'en_attente',
  String? notes,
}) {
  return Livraison(
    id: const Uuid().v4(),
    couturierId: couturierId,
    commandeId: commandeId,
    clientNom: clientNom,
    dateLivraison: dateLivraison,
    statut: statut,
    notes: notes,
    dateEnregistrement: DateTime.now(),
  );
}
