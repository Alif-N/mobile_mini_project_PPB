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
  final lokasiController = TextEditingController();

  int selectedReminder = 5;
  String? imagePath;
  int? selectedCategoryId;

  final primaryColor = Colors.blue;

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
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text(
                mode == Mode.create
                    ? "Create Inventory"
                    : mode == Mode.edit
                    ? "Edit Inventory"
                    : "Detail Inventory",
                style: TextStyle(color: primaryColor),
              ),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildTextField("Inventory Name", namaController,
                        readOnly: isReadOnly),
                    _buildTextField("Quantity", jumlahController,
                        readOnly: isReadOnly, isNumber: true),
                    _buildTextField("Condition", kondisiController,
                        readOnly: isReadOnly),
                    _buildTextField("Location", lokasiController,
                        readOnly: isReadOnly),

                    const SizedBox(height: 10),

                    /// CATEGORY
                    if (!isReadOnly)
                      _buildCategoryDropdown(setDialogState)
                    else
                      _buildCategoryDetail(),

                    /// REMINDER
                    if (!isReadOnly)
                      DropdownButtonFormField<int>(
                        value: selectedReminder,
                        decoration: const InputDecoration(
                            labelText: "Reminder"),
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

                    /// CAMERA
                    if (!isReadOnly)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                        ),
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

                    /// IMAGE PREVIEW
                    if (imagePath != null)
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
                if (!isReadOnly)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                    ),
                    onPressed: () async {
                      if (selectedCategoryId == null ||
                          namaController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Lengkapi data!")),
                        );
                        return;
                      }

                      if (mode == Mode.create) {
                        firestoreService.addInventory(
                          nama: namaController.text,
                          jumlah: int.tryParse(jumlahController.text) ?? 0,
                          kondisi: kondisiController.text,
                          lokasi: lokasiController.text,
                          categoryId: selectedCategoryId!,
                          imageUrl: imagePath ?? "",
                        );

                        await NotificationService.createNotification(
                          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                          title: "Inventaris Berhasil Disimpan",
                          body:
                          "${namaController.text} telah ditambahkan. Anda akan diingatkan untuk melakukan pengecekan dalam $selectedReminder detik.",
                        );

                        await NotificationService.createNotification(
                          id: DateTime.now().millisecondsSinceEpoch ~/ 1000 + 1,
                          title: "Pengingat Inventaris",
                          body:
                          "Saatnya melakukan pengecekan pada ${namaController.text}.",
                          scheduled: true,
                          interval: Duration(seconds: selectedReminder),
                        );
                      } else {
                        firestoreService.updateInventory(
                          id: docId!,
                          nama: namaController.text,
                          jumlah: int.tryParse(jumlahController.text) ?? 0,
                          kondisi: kondisiController.text,
                          lokasi: lokasiController.text,
                          categoryId: selectedCategoryId!,
                          imageUrl: imagePath ?? data?['imageUrl'] ?? "",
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

  Widget _buildTextField(String label, TextEditingController controller,
      {bool readOnly = false, bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: isNumber ? TextInputType.number : null,
        decoration: InputDecoration(
          labelText: label,
          border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(Function setDialogState) {
    return StreamBuilder<QuerySnapshot>(
      stream: getCategories(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();

        return DropdownButtonFormField<int>(
          value: selectedCategoryId,
          hint: const Text("Select Category"),
          items: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return DropdownMenuItem<int>(
              value: (data['id'] as num).toInt(),
              child: Text(data['nama']),
            );
          }).toList(),
          onChanged: (value) {
            setDialogState(() {
              selectedCategoryId = value;
            });
          },
        );
      },
    );
  }

  Widget _buildCategoryDetail() {
    return StreamBuilder<QuerySnapshot>(
      stream: getCategories(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final categories = snapshot.data!.docs;

        final filtered = categories.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['id'] == selectedCategoryId;
        }).toList();

        final categoryName = filtered.isNotEmpty
            ? (filtered.first.data()
        as Map<String, dynamic>)['nama']
            : '-';

        return Align(
          alignment: Alignment.centerLeft,
          child: Text("Category: $categoryName"),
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
          appBar: AppBar(
            title: const Text("Amazing Inventory"),
            backgroundColor: primaryColor,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () =>
                    FirebaseAuth.instance.signOut(),
              )
            ],
          ),

          floatingActionButton: FloatingActionButton(
            backgroundColor: primaryColor,
            onPressed: () {
              openInventoryBox(mode: Mode.create);
            },
            child: const Icon(Icons.add),
          ),

          body: StreamBuilder<QuerySnapshot>(
            stream: firestoreService.getInventories(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              var list = snapshot.data!.docs;

              if (list.isEmpty) {
                return const Center(child: Text("No inventory yet"));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  var doc = list[index];
                  var data = doc.data() as Map<String, dynamic>;

                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(
                        data['nama'],
                        style: const TextStyle(
                            fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                          "Qty: ${data['jumlah']} | ${data['kondisi']}"),
                      leading: const Icon(Icons.inventory),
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
                    ),
                  );
                },
              );
            },
          ),

          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(12),
            child: Text(
              "Login: ${user.email}",
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }
}