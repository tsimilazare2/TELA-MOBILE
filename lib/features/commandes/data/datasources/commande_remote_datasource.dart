import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/commande_model.dart';

abstract class CommandeRemoteDataSource {
  Future<void> addCommande(CommandeModel commande);
  Future<void> updateCommande(CommandeModel commande);
  Future<void> deleteCommande(String id);
  Future<List<CommandeModel>> getCommandes();
  Future<List<CommandeModel>> getCommandesByClientId(String clientId);
  Future<CommandeModel?> getCommandeById(String id);
}

class CommandeRemoteDataSourceImpl implements CommandeRemoteDataSource {
  final FirebaseFirestore firestore;

  CommandeRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> addCommande(CommandeModel commande) async {
    await firestore
        .collection('commandes')
        .doc(commande.id)
        .set(commande.toJson());
  }

  @override
  Future<void> updateCommande(CommandeModel commande) async {
    await firestore
        .collection('commandes')
        .doc(commande.id)
        .update(commande.toJson());
  }

  @override
  Future<void> deleteCommande(String id) async {
    await firestore.collection('commandes').doc(id).delete();
  }

  @override
  Future<List<CommandeModel>> getCommandes() async {
    final snapshot = await firestore.collection('commandes').get();
    return snapshot.docs
        .map((doc) => CommandeModel.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<List<CommandeModel>> getCommandesByClientId(String clientId) async {
    final snapshot = await firestore
        .collection('commandes')
        .where('clientId', isEqualTo: clientId)
        .get();
    return snapshot.docs
        .map((doc) => CommandeModel.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<CommandeModel?> getCommandeById(String id) async {
    final doc = await firestore.collection('commandes').doc(id).get();
    return doc.exists ? CommandeModel.fromJson(doc.data()!) : null;
  }
}
