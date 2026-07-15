import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../commandes/presentation/providers/commande_providers.dart';
import '../../data/datasources/mesure_local_datasource.dart';
import '../../data/repositories/mesure_repository_impl.dart';
import '../../domain/entities/mesure.dart';

final mesureLocalDataSourceProvider = Provider<MesureLocalDataSource>(
  (ref) => MesureLocalDataSourceImpl(),
);

final mesureRepositoryProvider = Provider<MesureRepository>((ref) {
  return MesureRepositoryImpl(
    localDataSource: ref.watch(mesureLocalDataSourceProvider),
    commandeRepository: ref.watch(commandeRepositoryProvider),
  );
});

final mesuresListProvider = FutureProvider<List<Mesure>>((ref) async {
  final repo = ref.watch(mesureRepositoryProvider);
  final session = ref.watch(authSessionProvider);
  final couturierId = session.couturierId;
  if (couturierId == null || couturierId.isEmpty) {
    debugPrint('No couturier ID available, returning empty mesures list');
    return [];
  }
  return repo.getMesuresByCouturierId(couturierId);
});

final addMesureProvider =
    FutureProvider.family<void, Mesure>((ref, mesure) async {
  final repo = ref.watch(mesureRepositoryProvider);
  await repo.addMesure(mesure);
  ref.invalidate(mesuresListProvider);
});

final updateMesureProvider = FutureProvider.family<void, Mesure>(
  (ref, mesure) async {
    final repo = ref.watch(mesureRepositoryProvider);
    await repo.updateMesure(mesure);
    ref.invalidate(mesuresListProvider);
  },
);

final deleteMesureProvider =
    FutureProvider.family<void, String>((ref, id) async {
  final repo = ref.watch(mesureRepositoryProvider);
  await repo.deleteMesure(id);
  ref.invalidate(mesuresListProvider);
});

Mesure createNewMesure({
  required String couturierId,
  required String clientId,
  required String commandeId,
  required String commandeLabel,
  required String clientNom,
  String? taille,
  double? tourPoitrine,
  double? tourTaille,
  double? tourHanche,
  double? longueurVetement,
  double? epaule,
  double? bras,
  String? commentaire,
}) {
  return Mesure(
    id: const Uuid().v4(),
    couturierId: couturierId,
    clientId: clientId,
    commandeId: commandeId,
    commandeLabel: commandeLabel,
    clientNom: clientNom,
    dateEnregistrement: DateTime.now(),
    taille: taille,
    tourPoitrine: tourPoitrine,
    tourTaille: tourTaille,
    tourHanche: tourHanche,
    longueurVetement: longueurVetement,
    epaule: epaule,
    bras: bras,
    commentaire: commentaire,
  );
}
