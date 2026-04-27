import 'package:amazing_inventory/screens/login.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:amazing_inventory/firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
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
  final lokasiController = TextEditingController();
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
    if (mode != Mode.create && data != null) {
      namaController.text = data['nama'] ?? '';
      jumlahController.text = data['jumlah'].toString();
      kondisiController.text = data['kondisi'] ?? '';
      lokasiController.text = data['location'] ?? '';
      selectedCategoryId = (data['categoryId'] as num).toInt();
      imagePath = data['imageUrl'];
      selectedReminder = data['reminder'] ?? 5;
    } else {
      namaController.clear();
      jumlahController.clear();
      kondisiController.clear();
      lokasiController.clear();
      selectedCategoryId = null;
      selectedReminder = 5;
      imagePath = null;
    }

    bool isReadOnly = mode == Mode.detail;

    showDialog(
      context: context,
      builder: (context) {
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
                      decoration:
                      const InputDecoration(labelText: "Inventory Name"),
                    ),
                    TextField(
                      controller: jumlahController,
                      readOnly: isReadOnly,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Quantity"),
                    ),
                    TextField(
                      controller: kondisiController,
                      readOnly: isReadOnly,
                      decoration:
                      const InputDecoration(labelText: "Condition"),
                    ),
                    TextField(
                      controller: lokasiController,
                      readOnly: isReadOnly,
                      decoration:
                      const InputDecoration(labelText: "Inventory Location"),
                    ),

                    const SizedBox(height: 10),

                    /// 🔥 DETAIL MODE → TAMPILKAN NAMA KATEGORI
                    if (isReadOnly)
                      StreamBuilder<QuerySnapshot>(
                        stream: getCategories(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return const SizedBox();

                          final categories = snapshot.data!.docs;

                          final filtered = categories.where((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            return data['id'] == selectedCategoryId;
                          }).toList();

                          final categoryName = filtered.isNotEmpty
                              ? (filtered.first.data() as Map<String, dynamic>)['nama']
                              : '-';

                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text("Kategori: $categoryName"),
                            ),
                          );
                        },
                      ),

                    /// 🔥 CREATE / EDIT → DROPDOWN
                    if (!isReadOnly)
                      StreamBuilder<QuerySnapshot>(
                        stream: getCategories(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const CircularProgressIndicator();
                          }

                          return DropdownButtonFormField<int>(
                            value: selectedCategoryId,
                            hint: const Text("Pilih Kategori"),
                            items: snapshot.data!.docs.map((doc) {
                              final dataCat =
                              doc.data() as Map<String, dynamic>;
                              return DropdownMenuItem<int>(
                                value: (dataCat['id'] as num).toInt(),
                                child: Text(dataCat['nama']),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedCategoryId = value;
                              });
                            },
                          );
                        },
                      ),

                    /// 🔥 REMINDER (HANYA CREATE / EDIT)
                    if (!isReadOnly)
                      DropdownButtonFormField<int>(
                        value: selectedReminder,
                        decoration: const InputDecoration(
                            labelText: "Reminder (detik)"),
                        items: const [
                          DropdownMenuItem(value: 5, child: Text("5 detik")),
                          DropdownMenuItem(value: 10, child: Text("10 detik")),
                          DropdownMenuItem(value: 15, child: Text("15 detik")),
                        ],
                        onChanged: (value) {
                          setDialogState(() {
                            selectedReminder = value!;
                          });
                        },
                      ),

                    const SizedBox(height: 10),

                    /// 🔥 BUTTON CAMERA (HANYA CREATE / EDIT)
                    if (!isReadOnly)
                      ElevatedButton.icon(
                        onPressed: () async {
                          final result =
                          await Navigator.pushNamed(context, 'camera');

                          if (result != null) {
                            setDialogState(() {
                              imagePath = result as String;
                            });
                          }
                        },
                        icon: const Icon(Icons.camera_alt),
                        label: const Text("Ambil Foto"),
                      ),

                    /// 🔥 PREVIEW GAMBAR (SEMUA MODE)
                    if (imagePath != null && imagePath!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: imagePath!.startsWith('http')
                            ? Image.network(imagePath!, height: 120)
                            : Image.file(File(imagePath!), height: 120),
                      ),
                  ],
                ),
              ),

              actions: [
                if (mode != Mode.detail)
                  MaterialButton(
                    onPressed: () {
                      if (selectedCategoryId == null ||
                          namaController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                              Text("Lengkapi data dan kategori!")),
                        );
                        return;
                      }

                      if (mode == Mode.create) {
                        firestoreService.addInventory(
                          nama: namaController.text,
                          jumlah:
                          int.tryParse(jumlahController.text) ?? 0,
                          kondisi: kondisiController.text,
                          lokasi: lokasiController.text,
                          categoryId: selectedCategoryId!,
                          imageUrl: imagePath ?? "",
                        );
                      } else {
                        firestoreService.updateInventory(
                          id: docId!,
                          nama: namaController.text,
                          jumlah:
                          int.tryParse(jumlahController.text) ?? 0,
                          kondisi: kondisiController.text,
                          lokasi: lokasiController.text,
                          categoryId: selectedCategoryId!,
                          imageUrl:
                          imagePath ?? data?['imageUrl'] ?? "",
                        );
                      }

                      Navigator.pop(context);
                    },
                    child: Text(
                        mode == Mode.create ? "Create" : "Update"),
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