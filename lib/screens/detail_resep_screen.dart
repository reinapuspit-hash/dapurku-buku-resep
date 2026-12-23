import 'package:material_ui/material_ui.dart';

import '../models/resep.dart';
import '../services/resep_storage.dart';
import '../utils/app_theme.dart';
import '../widgets/favorit_button.dart';
import '../widgets/glass_container.dart';
import 'form_resep_screen.dart';

class DetailResepScreen extends StatefulWidget {
  final Resep resep;

  const DetailResepScreen({super.key, required this.resep});

  @override
  State<DetailResepScreen> createState() => _DetailResepScreenState();
}

class _DetailResepScreenState extends State<DetailResepScreen> {
  final ResepStorage _storage = ResepStorage();
  final Set<int> _bahanDicentang = {};
  late Resep _resep;
  bool _memprosesFavorit = false;

  @override
  void initState() {
    super.initState();
    _resep = widget.resep;
  }

  _GayaKategori _gayaKategori(String kategori) {
    switch (kategori) {
      case 'Minuman':
        return const _GayaKategori(
          ikon: Icons.local_cafe,
          latar: AppColors.terracottaSoft,
          warnaIkon: AppColors.terracotta,
        );
      case 'Kue':
        return const _GayaKategori(
          ikon: Icons.cake,
          latar: AppColors.kueSoft,
          warnaIkon: AppColors.kueAccent,
        );
      default:
        return const _GayaKategori(
          ikon: Icons.restaurant,
          latar: AppColors.sageMuda,
          warnaIkon: AppColors.sage,
        );
    }
  }

  // Pisahkan per baris dan hapus penomoran/simbol awal agar tidak ganda.
  List<String> _pecahBaris(String teks) {
    return teks
        .split('\n')
        .map((b) => b.trim().replaceFirst(RegExp(r'^(\d+[.)]|[-•])\s+'), ''))
        .where((b) => b.isNotEmpty)
        .toList();
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  Future<void> _toggleFavorit() async {
    if (_memprosesFavorit) return;
    setState(() => _memprosesFavorit = true);

    final terbaru = _resep.copyWith(favorit: !_resep.favorit);
    try {
      await _storage.ubah(terbaru);
      if (!mounted) return;
      setState(() {
        _resep = terbaru;
        _memprosesFavorit = false;
      });
      ScaffoldMessenger.of(context).clearSnackBars();
      _tampilkanPesan(
        terbaru.favorit
            ? 'Resep berhasil ditambahkan ke favorit'
            : 'Resep berhasil dihapus dari favorit',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _memprosesFavorit = false);
      _tampilkanPesan('Gagal memperbarui favorit. Coba lagi.');
    }
  }

  void _toggleBahan(int index) {
    setState(() {
      if (_bahanDicentang.contains(index)) {
        _bahanDicentang.remove(index);
      } else {
        _bahanDicentang.add(index);
      }
    });
  }

  Future<void> _bukaUbah() async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final hasil = await Navigator.push<Resep>(
      context,
      MaterialPageRoute(builder: (context) => FormResepScreen(resep: _resep)),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _resep = hasil;
      // Reset checklist agar indeks lama tidak merujuk bahan baru setelah edit.
      _bahanDicentang.clear();
    });
    _tampilkanPesan('Resep berhasil diperbarui');
  }

  Future<void> _konfirmasiHapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus resep?'),
        content: Text('"${_resep.namaMasakan}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.hapus,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    try {
      await _storage.hapus(_resep.id);
      if (!mounted) return;
      Navigator.pop(context, true); // true = resep sudah dihapus
    } catch (_) {
      if (!mounted) return;
      _tampilkanPesan('Resep gagal dihapus. Coba lagi.');
    }
  }

  Widget _buatHeaderBagian({
    required String judul,
    required String badge,
    required IconData ikon,
    required Color latarIkon,
    required Color warnaIkon,
    bool badgeAktif = false,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: latarIkon,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(ikon, size: 18, color: warnaIkon),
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
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: badgeAktif ? AppColors.sageMuda : AppColors.background,
            borderRadius: BorderRadius.circular(AppRadii.chip),
            border: Border.all(
              color: badgeAktif ? AppColors.sageAccent : AppColors.garis,
            ),
          ),
          child: Text(
            badge,
            style: textTheme.bodySmall?.copyWith(
              color: badgeAktif ? AppColors.teks : AppColors.teksSekunder,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final gaya = _gayaKategori(_resep.kategori);
    final daftarBahan = _pecahBaris(_resep.bahan);
    final daftarLangkah = _pecahBaris(_resep.langkah);
    final jumlahSiap = _bahanDicentang
        .where((i) => i >= 0 && i < daftarBahan.length)
        .length;
    final semuaSiap = daftarBahan.isNotEmpty && jumlahSiap == daftarBahan.length;
    final badgeBahan = jumlahSiap > 0
        ? '$jumlahSiap/${daftarBahan.length} siap'
        : '${daftarBahan.length} item';

    return WarmKitchenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Detail Resep'),
          actions: [
            FavoritButton(
              favorit: _resep.favorit,
              warnaTidakAktif: AppColors.teks,
              onPressed: _memprosesFavorit ? null : _toggleFavorit,
            ),
            IconButton(
              onPressed: _bukaUbah,
              tooltip: 'Ubah resep',
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              onPressed: _konfirmasiHapus,
              tooltip: 'Hapus resep',
              icon: const Icon(Icons.delete_outline, color: AppColors.hapus),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Satu-satunya lapisan blur pada halaman detail agar tetap ringan di Redmi 9A.
                GlassContainer(
                  pakaiBlur: true,
                  sigmaBlur: 11,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: gaya.latar,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              gaya.ikon,
                              size: 24,
                              color: gaya.warnaIkon,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: gaya.latar,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.chip,
                                    ),
                                  ),
                                  child: Text(
                                    _resep.kategori,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.teks,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.schedule,
                                      size: 16,
                                      color: AppColors.teksSekunder,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_resep.waktuMasak} menit',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.teksSekunder,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _resep.namaMasakan,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.teks,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            '${daftarBahan.length} bahan',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.teksSekunder,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '•',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.teksMuted,
                            ),
                          ),
                          Text(
                            '${daftarLangkah.length} langkah',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.teksSekunder,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buatHeaderBagian(
                        judul: 'Bahan-bahan',
                        badge: badgeBahan,
                        ikon: Icons.format_list_bulleted_rounded,
                        latarIkon: AppColors.sageMuda,
                        warnaIkon: AppColors.sage,
                        badgeAktif: semuaSiap,
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      if (daftarBahan.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Belum ada bahan yang tercatat.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.teksSekunder,
                            ),
                          ),
                        )
                      else ...[
                        for (var i = 0; i < daftarBahan.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              color: AppColors.garis.withValues(alpha: 0.65),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Material(
                              color: _bahanDicentang.contains(i)
                                  ? AppColors.sageMuda.withValues(alpha: 0.5)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: () => _toggleBahan(i),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 1,
                                          right: 12,
                                        ),
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: Checkbox(
                                            value: _bahanDicentang.contains(i),
                                            onChanged: (_) => _toggleBahan(i),
                                            activeColor: AppColors.sage,
                                            checkColor: Colors.white,
                                            side: const BorderSide(
                                              color: AppColors.sageAccent,
                                              width: 1.5,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          daftarBahan[i],
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: _bahanDicentang.contains(i)
                                                ? AppColors.teksSekunder
                                                : AppColors.teks,
                                            decoration:
                                                _bahanDicentang.contains(i)
                                                    ? TextDecoration.lineThrough
                                                    : TextDecoration.none,
                                            decorationColor:
                                                AppColors.teksSekunder,
                                            height: 1.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (jumlahSiap > 0) ...[
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () =>
                                  setState(() => _bahanDicentang.clear()),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.teksSekunder,
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Reset centang'),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buatHeaderBagian(
                        judul: 'Langkah Memasak',
                        badge: '${daftarLangkah.length} langkah',
                        ikon: Icons.format_list_numbered_rounded,
                        latarIkon: AppColors.terracottaSoft,
                        warnaIkon: AppColors.terracotta,
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 14),
                      if (daftarLangkah.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Belum ada langkah yang tercatat.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.teksSekunder,
                            ),
                          ),
                        )
                      else
                        for (var i = 0; i < daftarLangkah.length; i++) ...[
                          if (i > 0)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Divider(
                                height: 1,
                                color: AppColors.garis.withValues(alpha: 0.65),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  alignment: Alignment.center,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: const BoxDecoration(
                                    color: AppColors.terracotta,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(
                                      daftarLangkah[i],
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: AppColors.teks,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GayaKategori {
  final IconData ikon;
  final Color latar;
  final Color warnaIkon;

  const _GayaKategori({
    required this.ikon,
    required this.latar,
    required this.warnaIkon,
  });
}
