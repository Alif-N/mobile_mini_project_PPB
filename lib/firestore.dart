import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference inventories =
  FirebaseFirestore.instance.collection('inventories');

  Future<void> addInventory({
    required String nama,
    required int jumlah,
    required String kondisi,
    required int categoryId,
    required String imageUrl,
    required String lokasi,
  }) {
    return inventories.add({
      'nama': nama,
      'jumlah': jumlah,
      'kondisi': kondisi,
      'categoryId': categoryId,
      'imageUrl': imageUrl,
      'location': lokasi,
      'createdAt': Timestamp.now(),
      'updatedAt': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getInventories() {
    return inventories.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateInventory({
    required String id,
    required String nama,
    required int jumlah,
    required String kondisi,
    required int categoryId,
    required String imageUrl,
    required String lokasi,
  }) {
    return inventories.doc(id).update({
      'nama': nama,
      'jumlah': jumlah,
      'kondisi': kondisi,
      'categoryId': categoryId,
      'imageUrl': imageUrl,
      'location': lokasi,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> deleteInventory(String id) {
    return inventories.doc(id).delete();
  }
}