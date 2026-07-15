import '../entities/client.dart';

abstract class ClientRepository {
  Future<void> addClient(Client client);
  Future<void> updateClient(Client client);
  Future<void> deleteClient(String id);
  Future<List<Client>> getClients();
  Future<List<Client>> getClientsByCouturier(String couturierId);
  Future<Client?> getClientById(String id);
}
