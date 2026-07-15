import '../../../../shared/services/local_auth_service.dart';
import '../../../commandes/domain/entities/commande.dart';
import '../../../commandes/domain/repositories/commande_repository.dart';
import '../../domain/entities/mesure.dart';
import '../datasources/mesure_local_datasource.dart';

abstract class MesureRepository {
  Future<List<Mesure>> getMesures();
  Future<List<Mesure>> getMesuresByCouturierId(String couturierId);
  Future<void> addMesure(Mesure mesure);
  Future<void> updateMesure(Mesure mesure);
  Future<void> deleteMesure(String id);
  Future<List<Mesure>> getMesuresByCommandeId(String commandeId);
}

class MesureRepositoryImpl implements MesureRepository {
  final MesureLocalDataSource localDataSource;
  final CommandeRepository commandeRepository;

  MesureRepositoryImpl({
    required this.localDataSource,
    required this.commandeRepository,
  });

  String _commandeLabelFromCommande(Commande commande) {
    return '${commande.typeCouture} - ${commande.tissu}';
  }

  Future<Mesure> _resolveMesureReferences(Mesure mesure) async {
    final commande =
        await commandeRepository.getCommandeById(mesure.commandeId);
    if (commande == null) {
      return mesure;
    }

    final resolvedMesure = mesure.copyWith(
      clientId: commande.clientId,
      clientNom: commande.clientNom,
      commandeLabel: _commandeLabelFromCommande(commande),
    );

    if (resolvedMesure.clientId != mesure.clientId ||
        resolvedMesure.clientNom != mesure.clientNom ||
        resolvedMesure.commandeLabel != mesure.commandeLabel) {
      await localDataSource.updateLocalMesure(resolvedMesure);
    }

    return resolvedMesure;
  }

  @override
  Future<void> addMesure(Mesure mesure) async {
    final mesureWithReferences = await _resolveMesureReferences(mesure);
    await localDataSource.addLocalMesure(mesureWithReferences);
  }

  @override
  Future<void> deleteMesure(String id) async {
    await localDataSource.deleteLocalMesure(id);
  }

  @override
  Future<List<Mesure>> getMesures() async {
    final mesures = await localDataSource.getCachedMesures();
    return Future.wait(mesures.map(_resolveMesureReferences));
  }

  @override
  Future<List<Mesure>> getMesuresByCouturierId(String couturierId) async {
    final mesures = await getMesures();
    return mesures
        .where((mesure) => mesure.couturierId == couturierId)
        .toList();
  }

  @override
  Future<List<Mesure>> getMesuresByCommandeId(String commandeId) async {
    return (await getMesures())
        .where(
          (mesure) =>
              mesure.commandeId == commandeId &&
              mesure.couturierId == LocalAuthService.currentCouturierId,
        )
        .toList();
  }

  @override
  Future<void> updateMesure(Mesure mesure) async {
    final mesureWithReferences = await _resolveMesureReferences(mesure);
    await localDataSource.updateLocalMesure(mesureWithReferences);
  }
}
