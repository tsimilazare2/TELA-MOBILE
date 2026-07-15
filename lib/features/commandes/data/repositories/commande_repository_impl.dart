import '../../../../shared/services/local_auth_service.dart';
import '../../../clients/domain/repositories/client_repository.dart';
import '../../domain/entities/commande.dart';
import '../../domain/repositories/commande_repository.dart';
import '../datasources/commande_local_datasource.dart';
import '../models/commande_model.dart';

class CommandeRepositoryImpl implements CommandeRepository {
  final CommandeLocalDataSource localDataSource;
  final ClientRepository clientRepository;

  CommandeRepositoryImpl({
    required this.localDataSource,
    required this.clientRepository,
  });

  Future<Commande> _resolveClientName(Commande commande) async {
    final client = await clientRepository.getClientById(commande.clientId);
    return commande.copyWith(clientNom: client?.nom ?? commande.clientNom);
  }

  @override
  Future<void> addCommande(Commande commande) async {
    final commandeWithName = await _resolveClientName(commande);
    final model = CommandeModel.fromDomain(commandeWithName);
    await localDataSource.addLocalCommande(model);
  }

  @override
  Future<void> updateCommande(Commande commande) async {
    final commandeWithName = await _resolveClientName(commande);
    final model = CommandeModel.fromDomain(commandeWithName);
    await localDataSource.updateLocalCommande(model);
  }

  @override
  Future<void> deleteCommande(String id) async {
    await localDataSource.deleteLocalCommande(id);
  }

  @override
  Future<List<Commande>> getCommandes() async {
    final cachedCommandes = await localDataSource.getCachedCommandes();
    return cachedCommandes.map((model) => model.toDomain()).toList();
  }

  @override
  Future<List<Commande>> getCommandesByClientId(String clientId) async {
    final commandes = await localDataSource.getCachedCommandes();
    return commandes
        .where(
          (model) =>
              model.clientId == clientId &&
              model.couturierId == LocalAuthService.currentCouturierId,
        )
        .map((model) => model.toDomain())
        .toList();
  }

  @override
  Future<List<Commande>> getCommandesByCouturierId(String couturierId) async {
    final commandes = await localDataSource.getCachedCommandes();
    return commandes
        .where((model) => model.couturierId == couturierId)
        .map((model) => model.toDomain())
        .toList();
  }

  @override
  Future<Commande?> getCommandeById(String id) async {
    final model = await localDataSource.getCommandeById(id);
    return model?.toDomain();
  }
}
