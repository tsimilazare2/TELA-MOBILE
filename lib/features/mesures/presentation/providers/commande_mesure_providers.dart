import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../commandes/presentation/providers/commande_providers.dart';
import '../../data/datasources/commande_mesure_local_datasource.dart';
import '../../data/repositories/commande_mesure_repository_impl.dart';
import '../../domain/entities/commande_mesure.dart';

// Datasource
final commandeMesureLocalDataSourceProvider =
    Provider<CommandeMesureLocalDataSource>((ref) {
  return CommandeMesureLocalDataSourceImpl();
});

// Repository
final commandeMesureRepositoryProvider =
    Provider<CommandeMesureRepository>((ref) {
  return CommandeMesureRepositoryImpl(
    localDataSource: ref.watch(commandeMesureLocalDataSourceProvider),
    commandeRepository: ref.watch(commandeRepositoryProvider),
  );
});

/// Mesures enregistrées pour une commande.
final commandeMesuresProvider =
    FutureProvider.family<List<CommandeMesure>, String>(
        (ref, commandeId) async {
  final repo = ref.watch(commandeMesureRepositoryProvider);
  return repo.getMesuresByCommandeId(commandeId);
});

/// Mesures d'une commande sous forme mesureId -> valeur,
/// utilisées pour pré-remplir le formulaire lors d'une modification.
final commandeMesuresMapProvider =
    FutureProvider.family<Map<String, double>, String>(
        (ref, commandeId) async {
  final mesures = await ref.watch(commandeMesuresProvider(commandeId).future);
  return {for (final mesure in mesures) mesure.mesureId: mesure.valeur};
});

/// Dernières mesures connues d'un client, pour la fonctionnalité
/// « Réutiliser les anciennes mesures ».
final dernieresMesuresClientProvider =
    FutureProvider.family<Map<String, double>, String>((ref, clientId) async {
  final repo = ref.watch(commandeMesureRepositoryProvider);
  return repo.getDernieresMesuresClient(clientId);
});

/// Paramètres de sauvegarde des mesures d'une commande.
class SaveCommandeMesuresParams {
  final String commandeId;
  final Map<String, double> valeurs;

  const SaveCommandeMesuresParams({
    required this.commandeId,
    required this.valeurs,
  });
}

/// Sauvegarde (remplace) les mesures d'une commande puis invalide les caches.
final saveCommandeMesuresProvider =
    FutureProvider.family<void, SaveCommandeMesuresParams>((ref, params) async {
  final repo = ref.watch(commandeMesureRepositoryProvider);
  await repo.saveMesuresForCommande(params.commandeId, params.valeurs);
  ref.invalidate(commandeMesuresProvider(params.commandeId));
  ref.invalidate(commandeMesuresMapProvider(params.commandeId));
});
