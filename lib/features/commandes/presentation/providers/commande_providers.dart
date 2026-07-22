import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../commandes/domain/entities/commande.dart';
import '../../../clients/domain/repositories/client_repository.dart';
import '../../../commandes/data/datasources/commande_local_datasource.dart';
import '../../../commandes/data/repositories/commande_repository_impl.dart';
import '../../../commandes/domain/repositories/commande_repository.dart';
import '../../../clients/presentation/providers/client_providers.dart';
import '../../../../shared/services/local_auth_service.dart';

// Datasources
final commandeLocalDataSourceProvider =
    Provider<CommandeLocalDataSource>((ref) {
  return CommandeLocalDataSourceImpl();
});

// Repository
final commandeRepositoryProvider = Provider<CommandeRepository>((ref) {
  return CommandeRepositoryImpl(
    localDataSource: ref.watch(commandeLocalDataSourceProvider),
    clientRepository: ref.watch(clientRepositoryProvider),
  );
});

// Usecases / State Management
final commandesListProvider = FutureProvider<List<Commande>>((ref) async {
  final repo = ref.watch(commandeRepositoryProvider);
  final session = ref.watch(authSessionProvider);
  final couturierId = session.couturierId;
  if (couturierId == null || couturierId.isEmpty) {
    debugPrint('⚠️ No couturier ID available, returning empty list');
    return [];
  }
  return repo.getCommandesByCouturierId(couturierId);
});

final commandesByClientIdProvider =
    FutureProvider.family<List<Commande>, String>((ref, clientId) async {
  final repo = ref.watch(commandeRepositoryProvider);
  return repo.getCommandesByClientId(clientId);
});

final commandesByCouturierIdProvider =
    FutureProvider.family<List<Commande>, String>((ref, couturierId) async {
  final repo = ref.watch(commandeRepositoryProvider);
  return repo.getCommandesByCouturierId(couturierId);
});

final addCommandeProvider =
    FutureProvider.family<void, Commande>((ref, commande) async {
  final repo = ref.watch(commandeRepositoryProvider);
  await repo.addCommande(commande);
  ref.invalidate(commandesListProvider);
});

final updateCommandeProvider =
    FutureProvider.family<void, Commande>((ref, commande) async {
  final repo = ref.watch(commandeRepositoryProvider);
  await repo.updateCommande(commande);
  ref.invalidate(commandesListProvider);
});

final deleteCommandeProvider =
    FutureProvider.family<void, String>((ref, commandeId) async {
  final repo = ref.watch(commandeRepositoryProvider);
  await repo.deleteCommande(commandeId);
  ref.invalidate(commandesListProvider);
});

final commandeByIdProvider =
    FutureProvider.family<Commande?, String>((ref, id) async {
  final commandes = await ref.watch(commandesListProvider.future);
  return commandes.where((c) => c.id == id).firstOrNull;
});

// Helper para crear una Commande con ID generado
Commande createNewCommande({
  required String clientId,
  required String clientNom,
  required String typeCouture,
  required String tissu,
  required int prix,
  DateTime? dateLivraisonPrevue,
  String? description,
  String genre = '',
  String categorie = '',
  String couleur = '',
  int quantite = 1,
  int avance = 0,
  String? photoPath,
}) {
  return Commande(
    id: const Uuid().v4(),
    couturierId: LocalAuthService.currentCouturierId ?? '',
    clientId: clientId,
    clientNom: clientNom,
    date: DateTime.now(),
    typeCouture: typeCouture,
    tissu: tissu,
    prix: prix,
    statut: CommandeStatut.enregistree,
    dateLivraisonPrevue: dateLivraisonPrevue,
    description: description,
    genre: genre,
    categorie: categorie,
    couleur: couleur,
    quantite: quantite,
    avance: avance,
    photoPath: photoPath,
  );
}
