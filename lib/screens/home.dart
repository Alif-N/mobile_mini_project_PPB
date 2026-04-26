import 'package:amazing_inventory/screens/login.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:amazing_inventory/firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:amazing_inventory/services/notification_service.dart';
import 'dart:io';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum Mode { create, edit, detail }

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService firestoreService = FirestoreService();

  final namaController = TextEditingController();
  final jumlahController = TextEditingController();
  final kondisiController = TextEditingController();
  int selectedReminder = 5;
  String? imagePath;

  int? selectedCategoryId;

  // 🔥 ambil kategori dari firestore
  Stream<QuerySnapshot> getCategories() {
    return FirebaseFirestore.instance.collection('categories').snapshots();
  }

  void openInventoryBox({
    Mode mode = Mode.create,
    String? docId,
    Map<String, dynamic>? data,
  }) {
    // 1. Reset atau inisialisasi data sebelum dialog muncul
    if (mode != Mode.create && data != null) {
      namaController.text = data['nama'] ?? '';
      jumlahController.text = data['jumlah'].toString();
      kondisiController.text = data['kondisi'] ?? '';
      selectedCategoryId = (data['categoryId'] as num).toInt();
      imagePath = data['imageUrl'];
      selectedReminder = data['reminder'] ?? 5;
    } else {
      // Jika Create, kosongkan field
      namaController.clear();
      jumlahController.clear();
      kondisiController.clear();
      selectedCategoryId = null;
      selectedReminder = 5;
      imagePath = null;
    }

    bool isReadOnly = mode == Mode.detail;

    showDialog(
      context: context,
      builder: (context) {
        // 🔥 GUNAKAN StatefulBuilder agar UI di dalam dialog bisa di-update
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                mode == Mode.create
                    ? "Create Inventory"
                    : mode == Mode.edit
                    ? "Edit Inventory"
                    : "Detail Inventory",
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaController,
                      readOnly: isReadOnly,
                      decoration: const InputDecoration(labelText: "Nama Barang"),
                    ),
                    TextField(
                      controller: jumlahController,
                      readOnly: isReadOnly,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Jumlah"),
                    ),
                    TextField(
                      controller: kondisiController,
                      readOnly: isReadOnly,
                      decoration: const InputDecoration(labelText: "Kondisi"),
                    ),
                    const SizedBox(height: 10),

                    // 🔥 DROPDOWN DARI FIRESTORE
                    if (!isReadOnly)
                      StreamBuilder<QuerySnapshot>(
                        stream: getCategories(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const CircularProgressIndicator();
                          }

                          var categories = snapshot.data!.docs;

                          return DropdownButtonFormField<int>(
                            value: selectedCategoryId,
                            hint: const Text("Pilih Kategori"),
                            items: snapshot.hasData
                                ? snapshot.data!.docs.map((doc) {
                              final dataCat = doc.data() as Map<String, dynamic>;
                              return DropdownMenuItem<int>(
                                value: (dataCat['id'] as num).toInt(),
                                child: Text(dataCat['nama']),
                              );
                            }).toList()
                                : [],
                            onChanged: isReadOnly
                                ? null // 🔥 disable saat detail
                                : (value) {
                              setDialogState(() {
                                selectedCategoryId = value;
                              });
                            },
                          );
                        },
                      ),

                    if (!isReadOnly)
                      DropdownButtonFormField<int>(
                        value: selectedReminder,
                        decoration: const InputDecoration(labelText: "Reminder (detik)"),
                        items: const [
                          DropdownMenuItem(value: 5, child: Text("5 detik")),
                          DropdownMenuItem(value: 10, child: Text("10 detik")),
                          DropdownMenuItem(value: 15, child: Text("15 detik")),
                        ],
                        onChanged: isReadOnly
                            ? null
                            : (value) {
                          setDialogState(() {
                            selectedReminder = value!;
                          });
                        },
                      ),

                    if (!isReadOnly)
                      Column(
                        children: [
                          if (!isReadOnly)
                            ElevatedButton.icon(
                              onPressed: () async {
                                final result = await Navigator.pushNamed(context, 'camera');

                                if (result != null) {
                                  setDialogState(() {
                                    imagePath = result as String;
                                  });
                                }
                              },
                              icon: const Icon(Icons.camera_alt),
                              label: const Text("Ambil Foto"),
                            ),

                          if (imagePath != null && imagePath!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Image.file(
                                File(imagePath!),
                                height: 120,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              actions: [
                if (mode != Mode.detail)
                  MaterialButton(
                    onPressed: () {
                      if (selectedCategoryId == null || namaController.text.isEmpty) {
                        // Tambahkan validasi sederhana
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Lengkapi data dan kategori!")),
                        );
                        return;
                      }

                      if (mode == Mode.create) {
                        firestoreService.addInventory(
                          nama: namaController.text,
                          jumlah: int.tryParse(jumlahController.text) ?? 0,
                          kondisi: kondisiController.text,
                          categoryId: selectedCategoryId!,
                          imageUrl: imagePath ?? "",
                        ).then((_) async {
                          await NotificationService.createNotification(
                            id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                            title: 'Reminder Inventory',
                            body: 'Cek kondisi inventaris "${namaController.text}" sekarang!',
                            scheduled: true,
                            interval: Duration(seconds: selectedReminder), // 🔥 dinamis dari user
                          );
                        });
                      } else {
                        firestoreService.updateInventory(
                          id: docId!,
                          nama: namaController.text,
                          jumlah: int.tryParse(jumlahController.text) ?? 0,
                          kondisi: kondisiController.text,
                          categoryId: selectedCategoryId!,
                          imageUrl: "",
                        );
                      }

                      Navigator.pop(context);
                    },
                    child: Text(mode == Mode.create ? "Create" : "Update"),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (!authSnapshot.hasData) return const LoginScreen();

        final user = authSnapshot.data!;

        return Scaffold(
          appBar: AppBar(title: const Text("Inventory App")),

          floatingActionButton: FloatingActionButton(
            onPressed: () {
              openInventoryBox(mode: Mode.create);
            },
            child: const Icon(Icons.add),
          ),

          body: Column(
            children: [
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: firestoreService.getInventories(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: Text("No data"));
                    }

                    var list = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        var doc = list[index];
                        var data =
                        doc.data() as Map<String, dynamic>;

                        return ListTile(
                          title: Text(data['nama']),
                          subtitle: Text(
                              "Jumlah: ${data['jumlah']} | Kondisi: ${data['kondisi']} | Category: ${data['categoryId']}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.visibility),
                                onPressed: () {
                                  openInventoryBox(
                                    mode: Mode.detail,
                                    data: data,
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  openInventoryBox(
                                    mode: Mode.edit,
                                    docId: doc.id,
                                    data: data,
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  firestoreService
                                      .deleteInventory(doc.id);
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text("Login: ${user.email}"),
                    ElevatedButton(
                      onPressed: () =>
                          FirebaseAuth.instance.signOut(),
                      child: const Text("Logout"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}