import 'package:hive/hive.dart';
import 'package:flutter/foundation.dart';
import '../models/client_model.dart';

abstract class ClientLocalDataSource {
  Future<void> cacheClients(List<ClientModel> clients);
  Future<List<ClientModel>> getCachedClients();
  Future<ClientModel?> getClientById(String id);
  Future<ClientModel?> getClientByTelephone(String telephone);
  Future<void> addLocalClient(ClientModel client);
  Future<void> updateLocalClient(ClientModel client);
  Future<void> deleteLocalClient(String id);
  Future<void> clear();
}

class ClientLocalDataSourceImpl implements ClientLocalDataSource {
  static const boxName = 'clients_box';

  @override
  Future<void> cacheClients(List<ClientModel> clients) async {
    final box = Hive.box<ClientModel>(boxName);
    await box.clear();
    for (var client in clients) {
      await box.put(client.id, client);
    }
  }

  @override
  Future<List<ClientModel>> getCachedClients() async {
    final box = Hive.box<ClientModel>(boxName);
    return box.values.toList();
  }

  @override
  Future<void> addLocalClient(ClientModel client) async {
    debugPrint(
        '💾 Adding client: ${client.nom}, couturierId: "${client.couturierId}"');
    final box = Hive.box<ClientModel>(boxName);
    await box.put(client.id, client);
    debugPrint('✅ Client added successfully');
  }

  @override
  Future<ClientModel?> getClientById(String id) async {
    final box = Hive.box<ClientModel>(boxName);
    return box.get(id);
  }

  @override
  Future<ClientModel?> getClientByTelephone(String telephone) async {
    final box = Hive.box<ClientModel>(boxName);
    for (final client in box.values) {
      if (client.telephone == telephone) {
        return client;
      }
    }
    return null;
  }

  @override
  Future<void> updateLocalClient(ClientModel client) async {
    final box = Hive.box<ClientModel>(boxName);
    await box.put(client.id, client);
  }

  @override
  Future<void> deleteLocalClient(String id) async {
    final box = Hive.box<ClientModel>(boxName);
    await box.delete(id);
  }

  @override
  Future<void> clear() async {
    final box = Hive.box<ClientModel>(boxName);
    await box.clear();
  }
}
