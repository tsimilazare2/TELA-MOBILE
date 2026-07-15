import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/client_model.dart';

abstract class ClientRemoteDataSource {
  Future<void> addClient(ClientModel client);
  Future<void> updateClient(ClientModel client);
  Future<void> deleteClient(String id);
  Future<List<ClientModel>> getClients();
  Future<ClientModel?> getClientById(String id);
}

class ClientRemoteDataSourceImpl implements ClientRemoteDataSource {
  final FirebaseFirestore firestore;

  ClientRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> addClient(ClientModel client) async {
    await firestore.collection('clients').doc(client.id).set(client.toJson());
  }

  @override
  Future<void> updateClient(ClientModel client) async {
    await firestore
        .collection('clients')
        .doc(client.id)
        .update(client.toJson());
  }

  @override
  Future<void> deleteClient(String id) async {
    await firestore.collection('clients').doc(id).delete();
  }

  @override
  Future<List<ClientModel>> getClients() async {
    final snapshot = await firestore.collection('clients').get();
    return snapshot.docs
        .map((doc) => ClientModel.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<ClientModel?> getClientById(String id) async {
    final doc = await firestore.collection('clients').doc(id).get();
    return doc.exists ? ClientModel.fromJson(doc.data()!) : null;
  }
}
