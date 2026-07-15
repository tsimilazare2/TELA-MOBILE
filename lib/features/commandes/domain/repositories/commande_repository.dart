import '../entities/commande.dart';

abstract class CommandeRepository {
  Future<void> addCommande(Commande commande);
  Future<void> updateCommande(Commande commande);
  Future<void> deleteCommande(String id);
  Future<List<Commande>> getCommandes();
  Future<List<Commande>> getCommandesByClientId(String clientId);
  Future<List<Commande>> getCommandesByCouturierId(String couturierId);
  Future<Commande?> getCommandeById(String id);
}
