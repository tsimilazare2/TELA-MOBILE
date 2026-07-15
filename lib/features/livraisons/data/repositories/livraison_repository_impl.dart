import '../../domain/entities/livraison.dart';
import '../../../commandes/domain/repositories/commande_repository.dart';
import '../datasources/livraison_local_datasource.dart';
import '../../../../shared/services/local_auth_service.dart';

abstract class LivraisonRepository {
  Future<List<Livraison>> getLivraisons();
  Future<List<Livraison>> getLivraisonsByCouturierId(String couturierId);
  Future<void> addLivraison(Livraison livraison);
  Future<void> updateLivraison(Livraison livraison);
  Future<void> deleteLivraison(String id);
  Future<List<Livraison>> getLivraisonsByCommandeId(String commandeId);
}

class LivraisonRepositoryImpl implements LivraisonRepository {
  final LivraisonLocalDataSource localDataSource;
  final CommandeRepository commandeRepository;

  LivraisonRepositoryImpl({
    required this.localDataSource,
    required this.commandeRepository,
  });

  @override
  Future<void> addLivraison(Livraison livraison) async {
    // Récupérer le nom du client via la commande
    final commande =
        await commandeRepository.getCommandeById(livraison.commandeId);
    final clientNom = commande?.clientNom ?? 'Client inconnu';

    // Créer la livraison avec le nom du client
    final livraisonWithName = livraison.copyWith(clientNom: clientNom);
    await localDataSource.addLocalLivraison(livraisonWithName);
  }

  @override
  Future<void> deleteLivraison(String id) async {
    await localDataSource.deleteLocalLivraison(id);
  }

  @override
  Future<List<Livraison>> getLivraisons() async {
    return localDataSource.getCachedLivraisons();
  }

  @override
  Future<List<Livraison>> getLivraisonsByCouturierId(String couturierId) async {
    final livraisons = await localDataSource.getCachedLivraisons();
    return livraisons
        .where((livraison) => livraison.couturierId == couturierId)
        .toList();
  }

  @override
  Future<List<Livraison>> getLivraisonsByCommandeId(String commandeId) async {
    return (await localDataSource.getCachedLivraisons())
        .where((livraison) =>
            livraison.commandeId == commandeId &&
            livraison.couturierId == LocalAuthService.currentCouturierId)
        .toList();
  }

  @override
  Future<void> updateLivraison(Livraison livraison) async {
    await localDataSource.updateLocalLivraison(livraison);
  }
}
