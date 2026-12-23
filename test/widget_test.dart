import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:buku_resep/main.dart';
import 'package:buku_resep/models/resep.dart';
import 'package:buku_resep/screens/detail_resep_screen.dart';
import 'package:buku_resep/screens/form_resep_screen.dart';
import 'package:buku_resep/services/resep_storage.dart';
import 'package:buku_resep/widgets/favorit_button.dart';
import 'package:buku_resep/widgets/resep_card.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Beranda dan Semua Resep menampilkan Belum ada data saat kosong', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Dapurku'), findsOneWidget);
    expect(find.text('Total Resep Tersimpan'), findsOneWidget);
    expect(find.text('Belum ada data'), findsOneWidget);

    await tester.tap(find.text('Semua Resep'));
    await tester.pumpAndSettle();
    expect(find.text('Cari nama resep...'), findsOneWidget);
    expect(find.text('Belum ada data'), findsOneWidget);
    // Hanya ada satu tombol Tambah Resep (FAB), bukan duplikat di Empty State.
    expect(find.text('Tambah Resep'), findsOneWidget);
  });

  testWidgets('Tombol favorit pada kartu menyinkronkan Beranda dan Favorit', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': '1',
          'namaMasakan': 'Nasi Goreng',
          'kategori': 'Makanan',
          'bahan': 'Nasi',
          'langkah': 'Goreng',
          'waktuMasak': 20,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Awalnya belum ada favorit.
    await tester.tap(find.text('Favorit').last);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada resep favorit'), findsOneWidget);

    // Toggle favorit dari kartu di tab Semua Resep.
    await tester.tap(find.text('Semua Resep'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah ke favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Resep berhasil ditambahkan ke favorit'), findsOneWidget);

    // Sinkron di tab Favorit, Beranda, dan tersimpan di shared_preferences.
    await tester.tap(find.text('Favorit').last);
    await tester.pumpAndSettle();
    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect((await ResepStorage().ambilSemua()).single.favorit, true);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsWidgets);

    // Hapus favorit dari tab Favorit.
    await tester.tap(find.text('Favorit').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus dari favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada resep favorit'), findsOneWidget);
    expect((await ResepStorage().ambilSemua()).single.favorit, false);
  });

  testWidgets('Pencarian, filter kategori, dan pengurutan bekerja bersamaan', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': '1',
          'namaMasakan': 'Nasi Goreng',
          'kategori': 'Makanan',
          'bahan': 'Nasi',
          'langkah': 'Goreng',
          'waktuMasak': 20,
        },
        {
          'id': '2',
          'namaMasakan': 'Ayam Bakar',
          'kategori': 'Makanan',
          'bahan': 'Ayam',
          'langkah': 'Bakar',
          'waktuMasak': 45,
        },
        {
          'id': '3',
          'namaMasakan': 'Es Teh',
          'kategori': 'Minuman',
          'bahan': 'Teh',
          'langkah': 'Seduh',
          'waktuMasak': 5,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Semua Resep'));
    await tester.pumpAndSettle();

    // Default A-Z: Ayam Bakar, Es Teh, Nasi Goreng.
    var kartu = tester.widgetList<ResepCard>(find.byType(ResepCard)).toList();
    expect(kartu.map((k) => k.resep.namaMasakan).toList(), [
      'Ayam Bakar',
      'Es Teh',
      'Nasi Goreng',
    ]);

    // Ubah sort ke Waktu tercepat: Es Teh (5), Nasi Goreng (20), Ayam Bakar (45).
    await tester.tap(find.byTooltip('Urutkan resep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Waktu tercepat'));
    await tester.pumpAndSettle();
    kartu = tester.widgetList<ResepCard>(find.byType(ResepCard)).toList();
    expect(kartu.map((k) => k.resep.namaMasakan).toList(), [
      'Es Teh',
      'Nasi Goreng',
      'Ayam Bakar',
    ]);

    // Filter Makanan + Waktu terlama: Ayam Bakar (45), Nasi Goreng (20).
    await tester.tap(find.widgetWithText(ChoiceChip, 'Makanan'));
    await tester.pump();
    await tester.tap(find.byTooltip('Urutkan resep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Waktu terlama'));
    await tester.pumpAndSettle();
    kartu = tester.widgetList<ResepCard>(find.byType(ResepCard)).toList();
    expect(kartu.map((k) => k.resep.namaMasakan).toList(), [
      'Ayam Bakar',
      'Nasi Goreng',
    ]);

    // Ubah sort ke Nama Z–A sambil filter Makanan aktif: Nasi Goreng, Ayam Bakar.
    await tester.tap(find.byTooltip('Urutkan resep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nama Z–A'));
    await tester.pumpAndSettle();
    kartu = tester.widgetList<ResepCard>(find.byType(ResepCard)).toList();
    expect(kartu.map((k) => k.resep.namaMasakan).toList(), [
      'Nasi Goreng',
      'Ayam Bakar',
    ]);

    // Cari tanpa hasil -> empty state pencarian + reset.
    await tester.enterText(find.byType(TextField), 'soto');
    await tester.pump();
    expect(find.text('Resep tidak ditemukan'), findsOneWidget);

    await tester.tap(find.text('Reset pencarian & filter'));
    await tester.pump();
    expect(find.byType(ResepCard), findsNWidgets(3));
  });

  testWidgets('Form memakai label Nama Resep dan memvalidasi input kosong/salah', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Resep'));
    await tester.pumpAndSettle();

    expect(find.text('Nama Resep'), findsOneWidget);
    expect(find.text('Masukkan nama resep'), findsOneWidget);
    expect(find.text('Nama masakan'), findsNothing);

    await tester.ensureVisible(find.text('Simpan Resep'));
    await tester.tap(find.text('Simpan Resep'));
    await tester.pumpAndSettle();

    expect(find.text('Nama Resep wajib diisi'), findsOneWidget);
    expect(find.text('Kategori wajib dipilih'), findsOneWidget);
    expect(find.text('Waktu memasak wajib diisi'), findsOneWidget);
    expect(find.text('Bahan-bahan wajib diisi'), findsOneWidget);
    expect(find.text('Langkah Memasak wajib diisi'), findsOneWidget);
  });

  testWidgets('Mode edit mempertahankan id dan status favorit', (
    WidgetTester tester,
  ) async {
    const resepLama = Resep(
      id: 'resep-kue-1',
      namaMasakan: 'Brownies Kukus',
      kategori: 'Kue',
      bahan: 'Tepung\nCokelat',
      langkah: 'Aduk\nKukus',
      waktuMasak: 40,
      favorit: true,
    );
    await ResepStorage().tambah(resepLama);

    await tester.pumpWidget(
      const MaterialApp(home: FormResepScreen(resep: resepLama)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ubah Resep'), findsOneWidget);
    expect(find.text('Brownies Kukus'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Waktu Memasak'),
      '45',
    );
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    final tersimpan = await ResepStorage().ambilSemua();
    expect(tersimpan.length, 1);
    expect(tersimpan.single.id, 'resep-kue-1');
    expect(tersimpan.single.kategori, 'Kue');
    expect(tersimpan.single.waktuMasak, 45);
    expect(tersimpan.single.favorit, true);
  });

  testWidgets('Detail Resep: favorit, edit, dan konfirmasi hapus tersinkronisasi', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': '10',
          'namaMasakan': 'Es Kopi Susu',
          'kategori': 'Minuman',
          'bahan': '1 shot espresso\n150 ml susu',
          'langkah': '1. Tuang es\n2. Masukkan susu dan kopi',
          'waktuMasak': 5,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Buka detail dari Beranda (gulir dulu bila kartu berada di bawah viewport).
    await tester.ensureVisible(find.text('Es Kopi Susu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Es Kopi Susu'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Resep'), findsOneWidget);
    expect(find.text('2 bahan'), findsOneWidget);
    expect(find.text('2 item'), findsOneWidget);
    expect(find.text('2 langkah'), findsNWidgets(2));
    expect(find.text('Tuang es'), findsOneWidget);

    // Toggle favorit di Detail -> tersimpan dan sinkron ke tab Favorit.
    await tester.tap(find.byTooltip('Tambah ke favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Resep berhasil ditambahkan ke favorit'), findsOneWidget);
    expect((await ResepStorage().ambilSemua()).single.favorit, true);

    // Edit dari Detail -> SnackBar diperbarui & waktu berubah.
    await tester.tap(find.byTooltip('Ubah resep'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Waktu Memasak'),
      '10',
    );
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    expect(find.text('Resep berhasil diperbarui'), findsOneWidget);
    expect(find.text('10 menit'), findsOneWidget);

    // Uji konfirmasi hapus: Batal dulu -> resep tetap ada.
    await tester.tap(find.byTooltip('Hapus resep'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus resep?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect((await ResepStorage().ambilSemua()).length, 1);

    // Kembali ke shell -> tab Favorit menampilkan Es Kopi Susu (10 menit).
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorit').last);
    await tester.pumpAndSettle();
    expect(find.text('Es Kopi Susu'), findsOneWidget);
    expect(find.text('10 menit'), findsOneWidget);

    // Buka detail lagi lalu Hapus -> kembali ke shell & data terhapus.
    await tester.tap(find.text('Es Kopi Susu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus resep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Resep berhasil dihapus'), findsOneWidget);
    expect(find.text('Belum ada resep favorit'), findsOneWidget);
    expect(await ResepStorage().ambilSemua(), isEmpty);
  });

  testWidgets('Masak Apa Hari Ini menangani data kosong dan 1 resep', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Masak Apa Hari Ini?'), findsOneWidget);
    expect(find.text('Pilih Resep'), findsNothing);
    expect(find.text('Lihat Detail'), findsNothing);

    // Tambah 1 resep lalu muat ulang aplikasi.
    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': '1',
          'namaMasakan': 'Soto Ayam',
          'kategori': 'Makanan',
          'bahan': 'Ayam\nSoun',
          'langkah': 'Rebus ayam',
          'waktuMasak': 30,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp(key: ValueKey('satu-resep')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Pilih Resep'));
    await tester.tap(find.text('Pilih Resep'));
    await tester.pumpAndSettle();

    expect(find.text('Acak Lagi'), findsOneWidget);
    expect(find.text('Lihat Detail'), findsOneWidget);

    await tester.tap(find.text('Lihat Detail'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Resep'), findsOneWidget);
    expect(find.text('Soto Ayam'), findsOneWidget);
  });

  testWidgets('Statistik aktual dan persistensi favorit setelah dibuka ulang', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': '1',
          'namaMasakan': 'Nasi Goreng',
          'kategori': 'Makanan',
          'bahan': 'Nasi',
          'langkah': 'Goreng',
          'waktuMasak': 20,
          'favorit': true,
        },
        {
          'id': '2',
          'namaMasakan': 'Es Teh',
          'kategori': 'Minuman',
          'bahan': 'Teh',
          'langkah': 'Seduh',
          'waktuMasak': 5,
        },
        {
          'id': '3',
          'namaMasakan': 'Brownies',
          'kategori': 'Kue',
          'bahan': 'Cokelat',
          'langkah': 'Panggang',
          'waktuMasak': 40,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp(key: ValueKey('buka-1')));
    await tester.pumpAndSettle();

    // Total 3; Makanan 1, Minuman 1, Kue 1, Favorit 1.
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(4));

    // Toggle Acak Lagi pada 3 resep harus mengganti rekomendasi tanpa error.
    await tester.ensureVisible(find.text('Pilih Resep'));
    await tester.tap(find.text('Pilih Resep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acak Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Lihat Detail'), findsOneWidget);

    // Simulasi aplikasi ditutup lalu dibuka kembali -> status favorit tetap ada.
    await tester.pumpWidget(const MyApp(key: ValueKey('buka-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorit').last);
    await tester.pumpAndSettle();
    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(find.text('Es Teh'), findsNothing);
    expect(find.text('Brownies'), findsNothing);
  });

  testWidgets('Tidak overflow di layar kecil 320x568 dengan teks panjang', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final langkahPanjang = List.generate(
      20,
      (i) => 'Langkah memasak ke-${i + 1} dengan penjelasan cukup panjang',
    ).join('\n');

    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': 'panjang-1',
          'namaMasakan':
              'Brownies Kukus Cokelat Keju Lumer Spesial Akhir Pekan',
          'kategori': 'Kue',
          'bahan': '200 gr cokelat\n100 gr tepung\n3 butir telur\n100 gr keju',
          'langkah': langkahPanjang,
          'waktuMasak': 60,
          'favorit': true,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp(key: ValueKey('layar-kecil')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Aktifkan Masak Apa Hari Ini? di layar kecil.
    await tester.ensureVisible(find.text('Pilih Resep'));
    await tester.tap(find.text('Pilih Resep'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Pindah ke Semua Resep & Favorit.
    await tester.tap(find.text('Semua Resep'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Favorit').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Buka Detail Resep (judul panjang + 20 langkah).
    await tester.tap(find.textContaining('Brownies Kukus').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Buka Form Ubah Resep.
    await tester.tap(find.byTooltip('Ubah resep'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Checklist bahan bersifat sementara dan tidak mengubah data resep', (
    WidgetTester tester,
  ) async {
    const resep = Resep(
      id: 'cek-1',
      namaMasakan: 'Nasi Goreng',
      kategori: 'Makanan',
      bahan: '2 piring nasi\n1 butir telur\n2 siung bawang putih',
      langkah: 'Tumis bawang\nMasukkan telur dan nasi',
      waktuMasak: 20,
    );
    await ResepStorage().tambah(resep);

    await tester.pumpWidget(
      const MaterialApp(home: DetailResepScreen(resep: resep)),
    );
    await tester.pumpAndSettle();

    expect(find.text('3 item'), findsOneWidget);
    List<Checkbox> boxes() =>
        tester.widgetList<Checkbox>(find.byType(Checkbox)).toList();
    expect(boxes().map((c) => c.value).toList(), [false, false, false]);

    // Centang bahan ke-2 saja -> hanya bahan ke-2 berubah & teks tetap terlihat.
    await tester.tap(find.text('1 butir telur'));
    await tester.pump();
    expect(boxes().map((c) => c.value).toList(), [false, true, false]);
    expect(find.text('1/3 siap'), findsOneWidget);
    expect(find.text('2 piring nasi'), findsOneWidget);
    expect(find.text('1 butir telur'), findsOneWidget);
    expect(find.text('2 siung bawang putih'), findsOneWidget);

    // Batal centang -> kembali 3 item.
    await tester.tap(find.text('1 butir telur'));
    await tester.pump();
    expect(boxes().map((c) => c.value).toList(), [false, false, false]);
    expect(find.text('3 item'), findsOneWidget);
    expect(find.text('Reset centang'), findsNothing);

    // Tombol Reset centang membersihkan seluruh tanda centang sekaligus.
    await tester.tap(find.text('2 piring nasi'));
    await tester.tap(find.text('2 siung bawang putih'));
    await tester.pump();
    expect(find.text('2/3 siap'), findsOneWidget);
    expect(find.text('Reset centang'), findsOneWidget);
    await tester.tap(find.text('Reset centang'));
    await tester.pump();
    expect(boxes().map((c) => c.value).toList(), [false, false, false]);
    expect(find.text('3 item'), findsOneWidget);

    // Centang ulang lalu pastikan data asli di storage tidak berubah.
    await tester.tap(find.text('2 piring nasi'));
    await tester.pump();
    final tersimpan = (await ResepStorage().ambilSemua()).single;
    expect(tersimpan.bahan, resep.bahan);

    // Edit resep -> checklist otomatis di-reset.
    await tester.tap(find.byTooltip('Ubah resep'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    expect(boxes().map((c) => c.value).toList(), [false, false, false]);
    expect(find.text('3 item'), findsOneWidget);

    // Buka ulang Detail Resep -> checklist kembali kosong.
    await tester.tap(find.text('2 piring nasi'));
    await tester.pump();
    expect(find.text('1/3 siap'), findsOneWidget);
    await tester.pumpWidget(
      const MaterialApp(
        key: ValueKey('buka-ulang-detail'),
        home: DetailResepScreen(resep: resep),
      ),
    );
    await tester.pumpAndSettle();
    expect(boxes().map((c) => c.value).toList(), [false, false, false]);
  });

  testWidgets('Checklist bahan menangani bahan kosong dan banyak bahan panjang', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const resepKosong = Resep(
      id: 'kosong-1',
      namaMasakan: 'Air Putih Hangat',
      kategori: 'Minuman',
      bahan: '   \n   ',
      langkah: 'Tuang air hangat',
      waktuMasak: 2,
    );
    await tester.pumpWidget(
      const MaterialApp(home: DetailResepScreen(resep: resepKosong)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada bahan yang tercatat.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final banyakBahan = List.generate(
      12,
      (i) => 'Bahan ke-${i + 1} dengan keterangan takaran cukup panjang',
    ).join('\n');
    final resepBanyak = Resep(
      id: 'banyak-1',
      namaMasakan: 'Sup Rempah Lengkap',
      kategori: 'Makanan',
      bahan: banyakBahan,
      langkah: 'Rebus semua bahan',
      waktuMasak: 40,
    );
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('banyak-bahan'),
        home: DetailResepScreen(resep: resepBanyak),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNWidgets(12));
    expect(tester.takeException(), isNull);
  });

  testWidgets('FavoritButton beranimasi, tooltip & area sentuh >= 44, dan tahan double tap', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': 'fav-anim-1',
          'namaMasakan': 'Teh Tarik',
          'kategori': 'Minuman',
          'bahan': 'Teh\nSusu kental manis',
          'langkah': 'Seduh dan tarik',
          'waktuMasak': 10,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp(key: ValueKey('uji-fav-anim')));
    await tester.pumpAndSettle();

    // Pindah ke tab Semua Resep agar ada tepat 1 FavoritButton.
    await tester.tap(find.text('Semua Resep'));
    await tester.pumpAndSettle();

    final tombol = find.byType(FavoritButton);
    expect(tombol, findsOneWidget);
    expect(find.byTooltip('Tambah ke favorit'), findsOneWidget);

    final ukuran = tester.getSize(tombol);
    expect(ukuran.width, greaterThanOrEqualTo(44));
    expect(ukuran.height, greaterThanOrEqualTo(44));

    // Double tap cepat: hanya 1 perubahan status yang dieksekusi sampai selesai.
    await tester.tap(tombol);
    await tester.tap(tombol);
    await tester.pump(const Duration(milliseconds: 60));

    // Pastikan AnimatedSwitcher & ScaleTransition aktif di tengah animasi.
    expect(
      find.descendant(of: tombol, matching: find.byType(AnimatedSwitcher)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tombol, matching: find.byType(ScaleTransition)),
      findsWidgets,
    );

    await tester.pumpAndSettle();
    expect(find.byTooltip('Hapus dari favorit'), findsOneWidget);
    expect((await ResepStorage().ambilSemua()).single.favorit, true);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Responsif tanpa overflow di layar kecil, normal, dan besar', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': 'resp-1',
          'namaMasakan': 'Ayam Panggang Madu Rosemary Spesial Keluarga',
          'kategori': 'Makanan',
          'bahan':
              '1 ekor ayam utuh ukuran sedang\n3 sendok makan madu hutan asli\n2 batang rosemary segar',
          'langkah':
              '1. Lumuri ayam dengan bumbu secara merata lalu diamkan.\n2. Panggang selama 45 menit hingga keemasan.',
          'waktuMasak': 60,
          'favorit': true,
        },
        {
          'id': 'resp-2',
          'namaMasakan': 'Es Susu Kurma Kayu Manis',
          'kategori': 'Minuman',
          'bahan': '250 ml susu\n5 butir kurma',
          'langkah': 'Blender hingga halus',
          'waktuMasak': 10,
        },
      ]),
    });

    final ukuranLayar = <Size>[
      const Size(320, 568), // layar kecil
      const Size(390, 844), // layar normal
      const Size(800, 1280), // layar besar / tablet
    ];

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (var i = 0; i < ukuranLayar.length; i++) {
      tester.view.physicalSize = ukuranLayar[i];
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: ukuranLayar[i],
            textScaler: const TextScaler.linear(1.15),
          ),
          child: MyApp(key: ValueKey('ukuran-$i')),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Semua Resep'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Favorit').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.textContaining('Ayam Panggang').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Checklist & tombol favorit tetap berjalan di setiap ukuran layar.
      await tester.ensureVisible(find.textContaining('1 ekor ayam').first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('1 ekor ayam').first);
      await tester.pump();
      expect(find.text('1/3 siap'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Tile Makanan, Minuman, Kue, dan Favorit di Beranda menavigasi dengan benar', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'daftar_resep': jsonEncode([
        {
          'id': '1',
          'namaMasakan': 'Nasi Goreng',
          'kategori': 'Makanan',
          'bahan': 'Nasi',
          'langkah': 'Goreng',
          'waktuMasak': 20,
        },
        {
          'id': '2',
          'namaMasakan': 'Es Teh',
          'kategori': 'Minuman',
          'bahan': 'Teh',
          'langkah': 'Seduh',
          'waktuMasak': 5,
          'favorit': true,
        },
        {
          'id': '3',
          'namaMasakan': 'Brownies',
          'kategori': 'Kue',
          'bahan': 'Cokelat',
          'langkah': 'Panggang',
          'waktuMasak': 40,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp(key: ValueKey('nav-kategori')));
    await tester.pumpAndSettle();

    // Tekan tile Makanan -> tab Semua Resep dengan filter Makanan aktif.
    await tester.tap(find.text('Makanan').first);
    await tester.pumpAndSettle();
    expect(find.byType(ResepCard), findsOneWidget);
    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(find.text('Es Teh'), findsNothing);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Makanan')).selected,
      true,
    );

    // Kembali ke Beranda lalu tekan Minuman.
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Minuman').first);
    await tester.pumpAndSettle();
    expect(find.byType(ResepCard), findsOneWidget);
    expect(find.text('Es Teh'), findsOneWidget);
    expect(find.text('Brownies'), findsNothing);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Minuman')).selected,
      true,
    );

    // Kembali ke Beranda lalu tekan Kue.
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kue').first);
    await tester.pumpAndSettle();
    expect(find.byType(ResepCard), findsOneWidget);
    expect(find.text('Brownies'), findsOneWidget);
    expect(find.text('Nasi Goreng'), findsNothing);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Kue')).selected,
      true,
    );

    // Kembali ke Beranda lalu tekan tile Favorit -> tab Favorit.
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorit').first);
    await tester.pumpAndSettle();
    expect(find.byType(ResepCard), findsOneWidget);
    expect(find.text('Es Teh'), findsOneWidget);
    expect(find.text('Nasi Goreng'), findsNothing);
    expect(find.text('Brownies'), findsNothing);
  });
}
