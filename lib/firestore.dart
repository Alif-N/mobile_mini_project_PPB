import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference inventories =
  FirebaseFirestore.instance.collection('inventories');

  // 🔹 CREATE INVENTARIS
  Future<void> addInventory({
    required String nama,
    required int jumlah,
    required String kondisi,
    required int categoryId,
    required String imageUrl,
    String? location,
  }) {
    return inventories.add({
      'nama': nama,
      'jumlah': jumlah,
      'kondisi': kondisi,
      'categoryId': categoryId,
      'imageUrl': imageUrl,
      'location': location,
      'createdAt': Timestamp.now(),
      'updatedAt': Timestamp.now(),
      'lastCheckedAt': Timestamp.now(),
    });
  }

  // 🔹 READ (STREAM REALTIME)
  Stream<QuerySnapshot> getInventories() {
    return inventories.orderBy('createdAt', descending: true).snapshots();
  }

  // 🔹 UPDATE INVENTARIS
  Future<void> updateInventory({
    required String id,
    required String nama,
    required int jumlah,
    required String kondisi,
    required int categoryId,
    required String imageUrl,
    String? location,
  }) {
    return inventories.doc(id).update({
      'nama': nama,
      'jumlah': jumlah,
      'kondisi': kondisi,
      'categoryId': categoryId,
      'imageUrl': imageUrl,
      'location': location,
      'updatedAt': Timestamp.now(),
      'lastCheckedAt': Timestamp.now(), // penting untuk notif
    });
  }

  // 🔹 DELETE INVENTARIS
  Future<void> deleteInventory(String id) {
    return inventories.doc(id).delete();
  }
}