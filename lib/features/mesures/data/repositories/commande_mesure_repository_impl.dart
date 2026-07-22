import 'package:uuid/uuid.dart';

import '../../../commandes/domain/entities/commande.dart';
import '../../../commandes/domain/repositories/commande_repository.dart';
import '../../domain/entities/commande_mesure.dart';
import '../datasources/commande_mesure_local_datasource.dart';

/// Gestion des valeurs de mesures rattachées aux commandes.
abstract class CommandeMesureRepository {
  Future<List<CommandeMesure>> getMesuresByCommandeId(String commandeId);

  /// Remplace les mesures d'une commande par les valeurs fournies
  /// (mesureId -> valeur).
  Future<void> saveMesuresForCommande(
    String commandeId,
    Map<String, double> valeurs,
  );

  /// Retourne les dernières mesures enregistrées pour un client
  /// (celles de sa commande la plus récente possédant des mesures),
  /// sous forme mesureId -> valeur.
  Future<Map<String, double>> getDernieresMesuresClient(String clientId);
}

class CommandeMesureRepositoryImpl implements CommandeMesureRepository {
  final CommandeMesureLocalDataSource localDataSource;
  final CommandeRepository commandeRepository;

  CommandeMesureRepositoryImpl({
    required this.localDataSource,
    required this.commandeRepository,
  });

  @override
  Future<List<CommandeMesure>> getMesuresByCommandeId(String commandeId) {
    return localDataSource.getByCommandeId(commandeId);
  }

  @override
  Future<void> saveMesuresForCommande(
    String commandeId,
    Map<String, double> valeurs,
  ) async {
    await localDataSource.deleteByCommandeId(commandeId);
    final mesures = valeurs.entries
        .map(
          (entry) => CommandeMesure(
            id: const Uuid().v4(),
            commandeId: commandeId,
            mesureId: entry.key,
            valeur: entry.value,
          ),
        )
        .toList();
    await localDataSource.saveAll(mesures);
  }

  @override
  Future<Map<String, double>> getDernieresMesuresClient(String clientId) async {
    final commandes =
        await commandeRepository.getCommandesByClientId(clientId);
    final commandesTriees = List<Commande>.from(commandes)
      ..sort((a, b) => b.date.compareTo(a.date));

    for (final commande in commandesTriees) {
      final mesures = await localDataSource.getByCommandeId(commande.id);
      if (mesures.isNotEmpty) {
        return {for (final mesure in mesures) mesure.mesureId: mesure.valeur};
      }
    }
    return {};
  }
}
