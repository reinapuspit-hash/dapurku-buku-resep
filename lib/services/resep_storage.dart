import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/resep.dart';

class ResepStorage {
  static const String _key = 'daftar_resep';

  // READ: String JSON -> List<Resep>
  Future<List<Resep>> ambilSemua() async {
    final prefs = await SharedPreferences.getInstance();
    final teksJson = prefs.getString(_key);
    if (teksJson == null) return [];

    final data = jsonDecode(teksJson) as List<dynamic>;
    return data
        .map((item) => Resep.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // List<Resep> -> String JSON -> shared_preferences
  Future<void> _simpanSemua(List<Resep> daftar) async {
    final prefs = await SharedPreferences.getInstance();
    final teksJson = jsonEncode(daftar.map((r) => r.toJson()).toList());
    final berhasil = await prefs.setString(_key, teksJson);
    if (!berhasil) throw Exception('Data gagal disimpan');
  }

  // CREATE
  Future<void> tambah(Resep resep) async {
    final daftar = await ambilSemua();
    daftar.add(resep);
    await _simpanSemua(daftar);
  }

  // UPDATE
  Future<void> ubah(Resep resep) async {
    final daftar = await ambilSemua();
    final index = daftar.indexWhere((r) => r.id == resep.id);
    if (index == -1) throw Exception('Resep tidak ditemukan');
    daftar[index] = resep;
    await _simpanSemua(daftar);
  }

  // DELETE
  Future<void> hapus(String id) async {
    final daftar = await ambilSemua();
    daftar.removeWhere((r) => r.id == id);
    await _simpanSemua(daftar);
  }
}
