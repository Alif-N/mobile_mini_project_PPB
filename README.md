# Amazing Inventory

Amazing Inventory adalah aplikasi manajemen inventaris berbasis mobile yang dibangun menggunakan **Flutter**. Aplikasi ini memungkinkan pengguna untuk melacak barang, jumlah, kondisi, dan lokasi secara efisien dengan integrasi cloud.

## 🚀 Fitur Utama

- **Autentikasi Pengguna**: Sistem Login dan Register yang aman menggunakan **Firebase Authentication**.
- **Manajemen Inventaris (CRUD)**:
    - Menambah barang baru dengan detail (nama, jumlah, kondisi, kategori, lokasi, dan gambar).
    - Menampilkan daftar inventaris secara real-time dari **Cloud Firestore**.
    - Memperbarui informasi barang.
    - Menghapus barang dari daftar.
- **Integrasi Kamera**: Mengambil foto barang secara langsung menggunakan kamera perangkat.
- **Notifikasi**: Sistem notifikasi lokal menggunakan **Awesome Notifications** untuk memberikan pengingat atau konfirmasi aksi.
- **Penyimpanan Cloud**: Data tersimpan secara aman di Firebase, memungkinkan sinkronisasi antar perangkat.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **Backend/Database**: [Firebase (Firestore & Auth)](https://firebase.google.com/)
- **State Management**: Flutter State Management
- **Library Penting**:
    - `firebase_core` & `firebase_auth`: Untuk layanan Firebase.
    - `cloud_firestore`: Database NoSQL real-time.
    - `awesome_notifications`: Untuk push notifications lokal.
    - `camera` & `gal`: Untuk fungsionalitas pengambilan dan penyimpanan foto.
    - `file_picker`: Untuk memilih file dari penyimpanan perangkat.

## 📋 Prasyarat

Sebelum menjalankan proyek ini, pastikan Anda telah menginstal:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versi terbaru direkomendasikan)
- [Dart SDK](https://dart.dev/get-started)
- Android Studio / VS Code dengan plugin Flutter & Dart.
- Akun Firebase untuk konfigurasi backend.

## ⚙️ Cara Menjalankan

1.  **Clone repositori ini**:
    ```bash
    git clone <repository-url>
    ```
2.  **Instal dependensi**:
    ```bash
    flutter pub get
    ```
3.  **Konfigurasi Firebase**:
    - Pastikan file `firebase_options.dart` sudah terkonfigurasi dengan project Firebase Anda.
    - Tambahkan file konfigurasi Android (`google-services.json`) dan iOS (`GoogleService-Info.plist`) jika diperlukan.
4.  **Jalankan aplikasi**:
    ```bash
    flutter run
    ```

## 📂 Struktur Folder
- `lib/screens/`: Berisi UI untuk Login, Register, Home, dan Kamera.
- `lib/services/`: Logika untuk notifikasi dan layanan pendukung lainnya.
- `lib/firestore.dart`: Service untuk interaksi langsung dengan database Firestore.
- `lib/main.dart`: Titik masuk utama aplikasi dan konfigurasi rute.
---
## Tantangan Dalam Pengerjaan Project
- Eksplorasi dan Implementasi bahasa Flutter
- Mengatur struktur widget
- Eksplorasi dan Implementasi fitur-fitur Firebase

## Saran Perbaikan Kedepan
- Konsistensi bahasa dalam UI aplikasi
- Menambahkan relasi data inventaris dengan user
- Scheduled Reminder tidak hanya sekali tapi berulang 
---
*Proyek ini dikembangkan sebagai bagian dari tugas mata kuliah Pemrograman Perangkat Bergerak (PPB).*
