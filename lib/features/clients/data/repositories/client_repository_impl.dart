import 'package:flutter/foundation.dart';
import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../datasources/client_local_datasource.dart';
import '../models/client_model.dart';

class ClientRepositoryImpl implements ClientRepository {
  final ClientLocalDataSource localDataSource;

  ClientRepositoryImpl({
    required this.localDataSource,
  });

  bool _hasDuplicateTelephone(
    List<ClientModel> clients,
    ClientModel candidate,
  ) {
    return clients.any(
      (client) =>
          client.telephone.trim() == candidate.telephone.trim() &&
          client.couturierId == candidate.couturierId &&
          client.id != candidate.id,
    );
  }

  @override
  Future<void> addClient(Client client) async {
    final model = ClientModel.fromDomain(client);
    final cachedClients = await localDataSource.getCachedClients();
    if (_hasDuplicateTelephone(cachedClients, model)) {
      throw Exception('Un client avec ce numéro existe déjà');
    }

    await localDataSource.addLocalClient(model);
  }

  @override
  Future<void> updateClient(Client client) async {
    final model = ClientModel.fromDomain(client);
    final cachedClients = await localDataSource.getCachedClients();
    if (_hasDuplicateTelephone(cachedClients, model)) {
      throw Exception('Un client avec ce numéro existe déjà');
    }
    await localDataSource.updateLocalClient(model);
  }

  @override
  Future<void> deleteClient(String id) async {
    await localDataSource.deleteLocalClient(id);
  }

  @override
  Future<List<Client>> getClients() async {
    final cachedClients = await localDataSource.getCachedClients();
    return cachedClients.map((model) => model.toDomain()).toList();
  }

  @override
  Future<List<Client>> getClientsByCouturier(String couturierId) async {
    final cachedClients = await localDataSource.getCachedClients();
    debugPrint('👥 Total clients in DB: ${cachedClients.length}');
    debugPrint('🎯 Filtering by couturierId: "$couturierId"');
    final filteredClients = cachedClients
        .where((model) => model.couturierId == couturierId)
        .map((model) => model.toDomain())
        .toList();
    debugPrint('✅ Filtered clients: ${filteredClients.length}');
    return filteredClients;
  }

  @override
  Future<Client?> getClientById(String id) async {
    final model = await localDataSource.getClientById(id);
    return model?.toDomain();
  }
}
