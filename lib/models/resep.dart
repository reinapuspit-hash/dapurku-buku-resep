class Resep {
  final String id;
  final String namaMasakan;
  final String kategori;
  final String bahan;
  final String langkah;
  final int waktuMasak; // dalam menit
  final bool favorit;

  const Resep({
    required this.id,
    required this.namaMasakan,
    required this.kategori,
    required this.bahan,
    required this.langkah,
    required this.waktuMasak,
    this.favorit = false,
  });

  // Map hasil jsonDecode -> objek Resep.
  // Key 'namaMasakan' tetap dipakai dan 'favorit' default false agar data Phase 1 tetap terbaca.
  factory Resep.fromJson(Map<String, dynamic> json) {
    return Resep(
      id: json['id'] as String,
      namaMasakan: json['namaMasakan'] as String,
      kategori: json['kategori'] as String,
      bahan: json['bahan'] as String,
      langkah: json['langkah'] as String,
      waktuMasak: json['waktuMasak'] as int,
      favorit: json['favorit'] as bool? ?? false,
    );
  }

  // Objek Resep -> Map yang siap di-jsonEncode.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'namaMasakan': namaMasakan,
      'kategori': kategori,
      'bahan': bahan,
      'langkah': langkah,
      'waktuMasak': waktuMasak,
      'favorit': favorit,
    };
  }

  Resep copyWith({
    String? id,
    String? namaMasakan,
    String? kategori,
    String? bahan,
    String? langkah,
    int? waktuMasak,
    bool? favorit,
  }) {
    return Resep(
      id: id ?? this.id,
      namaMasakan: namaMasakan ?? this.namaMasakan,
      kategori: kategori ?? this.kategori,
      bahan: bahan ?? this.bahan,
      langkah: langkah ?? this.langkah,
      waktuMasak: waktuMasak ?? this.waktuMasak,
      favorit: favorit ?? this.favorit,
    );
  }
}
