import '../models/resep.dart';

enum UrutanResep {
  namaAZ('Nama A–Z', 'A–Z'),
  namaZA('Nama Z–A', 'Z–A'),
  tercepat('Waktu tercepat', 'Tercepat'),
  terlama('Waktu terlama', 'Terlama');

  final String label;
  final String labelSingkat;

  const UrutanResep(this.label, this.labelSingkat);
}

/// Mengurutkan salinan daftar resep tanpa mengubah daftar asli.
List<Resep> urutkanResep(List<Resep> daftar, UrutanResep urutan) {
  final hasil = List<Resep>.from(daftar);
  hasil.sort((a, b) {
    final namaA = a.namaMasakan.toLowerCase();
    final namaB = b.namaMasakan.toLowerCase();
    switch (urutan) {
      case UrutanResep.namaAZ:
        return namaA.compareTo(namaB);
      case UrutanResep.namaZA:
        return namaB.compareTo(namaA);
      case UrutanResep.tercepat:
        final bandingWaktu = a.waktuMasak.compareTo(b.waktuMasak);
        return bandingWaktu != 0 ? bandingWaktu : namaA.compareTo(namaB);
      case UrutanResep.terlama:
        final bandingWaktu = b.waktuMasak.compareTo(a.waktuMasak);
        return bandingWaktu != 0 ? bandingWaktu : namaA.compareTo(namaB);
    }
  });
  return hasil;
}
