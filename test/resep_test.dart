import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:buku_resep/models/resep.dart';
import 'package:buku_resep/services/resep_storage.dart';
import 'package:buku_resep/utils/urutan_resep.dart';
import 'package:buku_resep/utils/validators.dart';

void main() {
  const contoh = Resep(
    id: '1',
    namaMasakan: 'Nasi Goreng',
    kategori: 'Makanan',
    bahan: 'Nasi\nTelur',
    langkah: 'Panaskan minyak\nMasukkan nasi',
    waktuMasak: 20,
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('toJson lalu fromJson menghasilkan data yang sama', () {
    final hasil = Resep.fromJson(contoh.toJson());
    expect(hasil.toJson(), contoh.toJson());
  });

  test('JSON lama Phase 1 tanpa favorit terbaca dengan default false', () {
    final jsonLama = {
      'id': '99',
      'namaMasakan': 'Soto Ayam',
      'kategori': 'Makanan',
      'bahan': 'Ayam\nBumbu',
      'langkah': 'Rebus ayam',
      'waktuMasak': 30,
    };
    final hasil = Resep.fromJson(jsonLama);
    expect(hasil.favorit, false);
    expect(hasil.namaMasakan, 'Soto Ayam');
  });

  test('tambah, ubah, favorit, dan hapus tersimpan di shared_preferences', () async {
    final storage = ResepStorage();
    expect(await storage.ambilSemua(), isEmpty);

    await storage.tambah(contoh);
    expect((await storage.ambilSemua()).single.bahan, 'Nasi\nTelur');
    expect((await storage.ambilSemua()).single.favorit, false);

    await storage.ubah(contoh.copyWith(waktuMasak: 25, favorit: true));
    final tersimpan = (await storage.ambilSemua()).single;
    expect(tersimpan.waktuMasak, 25);
    expect(tersimpan.favorit, true);

    await storage.hapus('1');
    expect(await storage.ambilSemua(), isEmpty);
  });

  test('validasi menolak input yang salah', () {
    expect(validasiWajib('   ', 'Nama Resep'), 'Nama Resep wajib diisi');
    expect(validasiWaktu(''), isNotNull);
    expect(validasiWaktu('abc'), isNotNull);
    expect(validasiWaktu('1.5'), isNotNull);
    expect(validasiWaktu('0'), isNotNull);
    expect(validasiWaktu('-5'), isNotNull);
    expect(validasiWaktu('20'), isNull);
  });

  test('urutkanResep mendukung A-Z, Z-A, tercepat, dan terlama', () {
    const daftar = [
      Resep(
        id: '1',
        namaMasakan: 'Nasi Goreng',
        kategori: 'Makanan',
        bahan: 'Nasi',
        langkah: 'Goreng',
        waktuMasak: 20,
      ),
      Resep(
        id: '2',
        namaMasakan: 'brownies',
        kategori: 'Kue',
        bahan: 'Cokelat',
        langkah: 'Panggang',
        waktuMasak: 45,
      ),
      Resep(
        id: '3',
        namaMasakan: 'Es Teh',
        kategori: 'Minuman',
        bahan: 'Teh',
        langkah: 'Seduh',
        waktuMasak: 5,
      ),
    ];

    expect(
      urutkanResep(daftar, UrutanResep.namaAZ).map((r) => r.id).toList(),
      ['2', '3', '1'],
    );
    expect(
      urutkanResep(daftar, UrutanResep.namaZA).map((r) => r.id).toList(),
      ['1', '3', '2'],
    );
    expect(
      urutkanResep(daftar, UrutanResep.tercepat).map((r) => r.id).toList(),
      ['3', '1', '2'],
    );
    expect(
      urutkanResep(daftar, UrutanResep.terlama).map((r) => r.id).toList(),
      ['2', '1', '3'],
    );
    // Daftar asli tidak berubah.
    expect(daftar.map((r) => r.id).toList(), ['1', '2', '3']);
  });
}
