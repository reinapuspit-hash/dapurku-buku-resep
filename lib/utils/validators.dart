String? validasiWajib(String? value, String namaField) {
  if (value == null || value.trim().isEmpty) {
    return '$namaField wajib diisi';
  }
  return null;
}

String? validasiWaktu(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Waktu memasak wajib diisi';
  }
  final angka = int.tryParse(value.trim());
  if (angka == null) return 'Waktu memasak harus berupa angka bulat';
  if (angka <= 0) return 'Waktu memasak harus lebih dari 0 menit';
  return null;
}
