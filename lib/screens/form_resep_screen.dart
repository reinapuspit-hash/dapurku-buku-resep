import 'package:material_ui/material_ui.dart';

import '../models/resep.dart';
import '../services/resep_storage.dart';
import '../utils/app_theme.dart';
import '../utils/konstanta.dart';
import '../utils/validators.dart';
import '../widgets/glass_container.dart';

class FormResepScreen extends StatefulWidget {
  final Resep? resep;

  const FormResepScreen({super.key, this.resep});

  @override
  State<FormResepScreen> createState() => _FormResepScreenState();
}

class _FormResepScreenState extends State<FormResepScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storage = ResepStorage();

  late final TextEditingController _nama;
  late final TextEditingController _waktu;
  late final TextEditingController _bahan;
  late final TextEditingController _langkah;

  String? _kategori;
  bool _menyimpan = false;

  bool get _modeUbah => widget.resep != null;

  @override
  void initState() {
    super.initState();
    final lama = widget.resep;
    _nama = TextEditingController(text: lama?.namaMasakan ?? '');
    _waktu = TextEditingController(
      text: lama != null ? lama.waktuMasak.toString() : '',
    );
    _bahan = TextEditingController(text: lama?.bahan ?? '');
    _langkah = TextEditingController(text: lama?.langkah ?? '');
    _kategori = lama?.kategori;
  }

  @override
  void dispose() {
    _nama.dispose();
    _waktu.dispose();
    _bahan.dispose();
    _langkah.dispose();
    super.dispose();
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Minuman':
        return Icons.local_cafe;
      case 'Kue':
        return Icons.cake;
      default:
        return Icons.restaurant;
    }
  }

  Color _warnaIkonKategori(String kategori) {
    switch (kategori) {
      case 'Minuman':
        return AppColors.terracotta;
      case 'Kue':
        return AppColors.kueAccent;
      default:
        return AppColors.sage;
    }
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    final resep = Resep(
      // Mode ubah memakai id dan status favorit lama; mode tambah membuat id baru.
      id: widget.resep?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      namaMasakan: _nama.text.trim(),
      kategori: _kategori!, // aman: sudah lolos validator
      bahan: _bahan.text.trim(),
      langkah: _langkah.text.trim(),
      waktuMasak: int.parse(_waktu.text.trim()),
      favorit: widget.resep?.favorit ?? false,
    );

    try {
      if (_modeUbah) {
        await _storage.ubah(resep);
      } else {
        await _storage.tambah(resep);
      }
      if (!mounted) return;
      Navigator.pop(context, resep);
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resep gagal disimpan. Coba lagi.')),
      );
    }
  }

  Widget _buatJudulBagian(String judul, IconData ikon) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.sageMuda,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(ikon, size: 18, color: AppColors.sage),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            judul,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.teks,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return WarmKitchenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(_modeUbah ? 'Ubah Resep' : 'Tambah Resep'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                    child: Text(
                      _modeUbah
                          ? 'Perbarui detail resep — perubahan tersimpan otomatis tanpa membuat data ganda.'
                          : 'Catat resep makanan, minuman, atau kue pilihan Anda.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.teksSekunder,
                      ),
                    ),
                  ),
                  GlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buatJudulBagian(
                          'Informasi Dasar',
                          Icons.menu_book_rounded,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nama,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nama Resep',
                            hintText: 'Masukkan nama resep',
                            prefixIcon: Icon(
                              Icons.edit_note_rounded,
                              color: AppColors.teksSekunder,
                            ),
                          ),
                          validator: (value) =>
                              validasiWajib(value, 'Nama Resep'),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _kategori,
                          isExpanded: true,
                          hint: const Text('Pilih kategori'),
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                          ),
                          items: daftarKategori
                              .map(
                                (kategori) => DropdownMenuItem(
                                  value: kategori,
                                  child: Row(
                                    children: [
                                      Icon(
                                        _ikonKategori(kategori),
                                        size: 18,
                                        color: _warnaIkonKategori(kategori),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        kategori,
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: AppColors.teks,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _kategori = value),
                          validator: (value) =>
                              value == null ? 'Kategori wajib dipilih' : null,
                        ),
                        const SizedBox(height: 16),
                        // Sengaja tanpa digitsOnly agar pesan validator angka bisa diuji.
                        TextFormField(
                          controller: _waktu,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Waktu Memasak',
                            hintText: 'Contoh: 20',
                            prefixIcon: Icon(
                              Icons.schedule,
                              color: AppColors.teksSekunder,
                            ),
                            suffixText: 'menit',
                          ),
                          validator: validasiWaktu,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buatJudulBagian(
                          'Bahan & Langkah',
                          Icons.format_list_bulleted_rounded,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _bahan,
                          minLines: 4,
                          maxLines: 8,
                          keyboardType: TextInputType.multiline,
                          scrollPadding: const EdgeInsets.only(bottom: 100),
                          decoration: const InputDecoration(
                            labelText: 'Bahan-bahan',
                            hintText: 'Tulis satu bahan per baris',
                            helperText:
                                'Tekan Enter untuk memisahkan tiap bahan',
                            helperMaxLines: 2,
                            alignLabelWithHint: true,
                          ),
                          validator: (value) =>
                              validasiWajib(value, 'Bahan-bahan'),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _langkah,
                          minLines: 5,
                          maxLines: 10,
                          keyboardType: TextInputType.multiline,
                          scrollPadding: const EdgeInsets.only(bottom: 120),
                          decoration: const InputDecoration(
                            labelText: 'Langkah Memasak',
                            hintText: 'Tulis satu langkah per baris',
                            helperText:
                                'Tiap baris otomatis diberi nomor di halaman detail',
                            helperMaxLines: 2,
                            alignLabelWithHint: true,
                          ),
                          validator: (value) =>
                              validasiWajib(value, 'Langkah Memasak'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _menyimpan ? null : _simpan,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: _menyimpan
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      _menyimpan
                          ? 'Menyimpan...'
                          : (_modeUbah ? 'Simpan Perubahan' : 'Simpan Resep'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
