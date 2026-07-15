import '../../../../shared/services/local_auth_service.dart';
import '../../../clients/domain/repositories/client_repository.dart';
import '../../domain/entities/rendezvous.dart';
import '../datasources/rendezvous_local_datasource.dart';

abstract class RendezVousRepository {
  Future<List<RendezVous>> getRendezVous();
  Future<List<RendezVous>> getRendezVousByCouturierId(String couturierId);
  Future<void> addRendezVous(RendezVous rendezvous);
  Future<void> updateRendezVous(RendezVous rendezvous);
  Future<void> deleteRendezVous(String id);
  Future<List<RendezVous>> getRendezVousByClientId(String clientId);
}

class RendezVousRepositoryImpl implements RendezVousRepository {
  final RendezVousLocalDataSource localDataSource;
  final ClientRepository clientRepository;

  RendezVousRepositoryImpl({
    required this.localDataSource,
    required this.clientRepository,
  });

  Future<RendezVous> _resolveClientName(RendezVous rendezvous) async {
    final client = await clientRepository.getClientById(rendezvous.clientId);
    return rendezvous.copyWith(clientNom: client?.nom ?? rendezvous.clientNom);
  }

  @override
  Future<void> addRendezVous(RendezVous rendezvous) async {
    final rendezvousWithName = await _resolveClientName(rendezvous);
    await localDataSource.addLocalRendezVous(rendezvousWithName);
  }

  @override
  Future<void> deleteRendezVous(String id) async {
    await localDataSource.deleteLocalRendezVous(id);
  }

  @override
  Future<List<RendezVous>> getRendezVous() async {
    return localDataSource.getCachedRendezVous();
  }

  @override
  Future<List<RendezVous>> getRendezVousByCouturierId(
      String couturierId) async {
    final rendezvous = await localDataSource.getCachedRendezVous();
    return rendezvous.where((rv) => rv.couturierId == couturierId).toList();
  }

  @override
  Future<List<RendezVous>> getRendezVousByClientId(String clientId) async {
    return (await localDataSource.getCachedRendezVous())
        .where(
          (rv) =>
              rv.clientId == clientId &&
              rv.couturierId == LocalAuthService.currentCouturierId,
        )
        .toList();
  }

  @override
  Future<void> updateRendezVous(RendezVous rendezvous) async {
    final rendezvousWithName = await _resolveClientName(rendezvous);
    await localDataSource.updateLocalRendezVous(rendezvousWithName);
  }
}
