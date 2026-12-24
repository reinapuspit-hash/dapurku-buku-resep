🍳 Dapurku — Buku Resep Masakan

Resep Favorit, Cerita di Setiap Sajian.

Dapurku adalah aplikasi mobile berbasis Flutter yang dikembangkan untuk membantu pengguna menyimpan, mengelola, dan menemukan resep masakan pribadi dengan mudah. Aplikasi ini menyediakan fitur pengelolaan resep, kategori, pencarian, favorit, hingga checklist bahan memasak dalam satu aplikasi.

✨ Fitur Utama

Beranda: Menampilkan ringkasan jumlah resep berdasarkan kategori.

Manajemen Resep: Menambahkan, melihat, mengedit, dan menghapus resep (CRUD).

Kategori Resep: Mengelompokkan resep menjadi Makanan, Minuman, dan Kue.

Pencarian Resep: Mencari resep berdasarkan nama.

Filter Kategori: Menampilkan resep berdasarkan kategori tertentu.

Pengurutan Resep: Mengurutkan resep berdasarkan nama A–Z, Z–A, waktu tercepat, dan waktu terlama.

Favorit: Menandai dan menyimpan resep favorit.

Masak Apa Hari Ini?: Mendapatkan rekomendasi acak dari resep yang tersimpan.

Checklist Bahan: Mencentang bahan yang sudah disiapkan sebelum memasak.

Detail Resep: Menampilkan daftar bahan dan langkah-langkah memasak.

Penyimpanan Lokal: Data resep dan favorit tetap tersimpan meskipun aplikasi ditutup.

🎨 Tampilan Aplikasi

Dapurku menggunakan konsep desain Elegant Glassmorphism — Warm Kitchen Edition, dengan perpaduan warna hangat, elemen transparan, dan tampilan yang sederhana serta nyaman digunakan.

🛠️ Teknologi yang Digunakan

Teknologi

Kegunaan

Flutter

Framework pengembangan aplikasi

Dart

Bahasa pemrograman

SharedPreferences

Penyimpanan data lokal

JSON

Format penyimpanan dan pengelolaan data

Material UI

Komponen antarmuka aplikasi

📱 Persyaratan

Flutter SDK

Dart SDK

Android Studio atau Visual Studio Code

Emulator Android atau perangkat Android

🚀 Cara Menjalankan Project

Clone repository:

git clone https://github.com/reinapuspit-hash/dapurku-buku-resep.git

Masuk ke direktori project:

cd dapurku-buku-resep

Install dependencies:

flutter pub get

Jalankan aplikasi:

flutter run

🧪 Pengujian

Project telah melalui pengujian otomatis dengan hasil:

flutter analyze — No issues found.

flutter test — All tests passed (19 tests).

flutter build apk --debug — Build berhasil.

📂 Struktur Project

lib/
├── main.dart
├── models/
│   └── resep.dart
├── screens/
│   ├── beranda_screen.dart
│   ├── daftar_resep_screen.dart
│   ├── detail_resep_screen.dart
│   ├── favorit_screen.dart
│   ├── form_resep_screen.dart
│   └── main_shell_screen.dart
├── services/
│   └── resep_storage.dart
├── utils/
│   ├── app_theme.dart
│   ├── konstanta.dart
│   ├── urutan_resep.dart
│   └── validators.dart
└── widgets/
    ├── dapurku_logo.dart
    ├── empty_state.dart
    ├── favorit_button.dart
    ├── filter_kategori.dart
    ├── glass_container.dart
    └── resep_card.dart

test/
├── resep_test.dart
└── widget_test.dart

assets/
└── branding/
    └── dapurku_logo.png

👩‍💻 Pengembang

Ni Putu Reina Puspita

Program Studi Sistem Informasi

Project UAS Pemrograman Mobile

🔗 Repository

GitHub — Dapurku Buku Resep

Dapurku — Resep Favorit, Cerita di Setiap Sajian.
