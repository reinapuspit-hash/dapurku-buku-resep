import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/resep.dart';
import '../utils/app_theme.dart';
import '../utils/konstanta.dart';
import '../widgets/dapurku_logo.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_container.dart';
import '../widgets/resep_card.dart';

class BerandaScreen extends StatefulWidget {
  final List<Resep> semuaResep;
  final bool memuat;
  final bool gagal;
  final VoidCallback onMuatUlang;
  final VoidCallback onTambah;
  final ValueChanged<Resep> onBukaDetail;
  final ValueChanged<Resep> onToggleFavorit;
  final VoidCallback onLihatSemua;
  final ValueChanged<String> onPilihKategori;
  final VoidCallback onBukaFavorit;

  const BerandaScreen({
    super.key,
    required this.semuaResep,
    required this.memuat,
    required this.gagal,
    required this.onMuatUlang,
    required this.onTambah,
    required this.onBukaDetail,
    required this.onToggleFavorit,
    required this.onLihatSemua,
    required this.onPilihKategori,
    required this.onBukaFavorit,
  });

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  final Random _random = Random();
  String? _idRekomendasi;

  int _hitungKategori(String kategori) {
    return widget.semuaResep.where((r) => r.kategori == kategori).length;
  }

  /// Selalu ambil versi terbaru resep dari [widget.semuaResep] agar sinkron
  /// setelah resep diedit, dihapus, atau diubah status favoritnya.
  Resep? get _rekomendasiAktif {
    if (_idRekomendasi == null) return null;
    for (final r in widget.semuaResep) {
      if (r.id == _idRekomendasi) return r;
    }
    return null;
  }

  void _pilihResepAcak() {
    final daftar = widget.semuaResep;
    if (daftar.isEmpty) return;

    if (daftar.length == 1) {
      setState(() => _idRekomendasi = daftar.first.id);
      return;
    }

    // Jika lebih dari 1 resep, hindari memilih resep yang sama berturut-turut.
    final kandidat = daftar.where((r) => r.id != _idRekomendasi).toList();
    final dipilih = kandidat[_random.nextInt(kandidat.length)];
    setState(() => _idRekomendasi = dipilih.id);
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

  Color _latarKategori(String kategori) {
    switch (kategori) {
      case 'Minuman':
        return AppColors.terracottaSoft;
      case 'Kue':
        return AppColors.kueSoft;
      default:
        return AppColors.sageMuda;
    }
  }

  Widget _buatTileStatistik({
    required BuildContext context,
    required IconData ikon,
    required String label,
    required int jumlah,
    required Color warnaLatar,
    required Color warnaIkon,
    required VoidCallback onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(14);
    return Material(
      color: warnaLatar,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: warnaIkon.withValues(alpha: 0.16),
        highlightColor: warnaIkon.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(ikon, size: 18, color: warnaIkon),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.teks,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$jumlah',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.teks,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buatBagianRingkasan(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = widget.semuaResep.length;
    final totalFavorit = widget.semuaResep.where((r) => r.favorit).length;

    return GlassContainer(
      pakaiBlur: true,
      sigmaBlur: 9,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Resep Tersimpan',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.teksSekunder,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$total',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.terracotta,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.terracottaSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 26,
                  color: AppColors.terracotta,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buatTileStatistik(
                  context: context,
                  ikon: Icons.restaurant,
                  label: 'Makanan',
                  jumlah: _hitungKategori('Makanan'),
                  warnaLatar: AppColors.sageMuda,
                  warnaIkon: AppColors.sage,
                  onTap: () => widget.onPilihKategori('Makanan'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buatTileStatistik(
                  context: context,
                  ikon: Icons.local_cafe,
                  label: 'Minuman',
                  jumlah: _hitungKategori('Minuman'),
                  warnaLatar: AppColors.terracottaSoft,
                  warnaIkon: AppColors.terracotta,
                  onTap: () => widget.onPilihKategori('Minuman'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buatTileStatistik(
                  context: context,
                  ikon: Icons.cake,
                  label: 'Kue',
                  jumlah: _hitungKategori('Kue'),
                  warnaLatar: AppColors.kueSoft,
                  warnaIkon: AppColors.kueAccent,
                  onTap: () => widget.onPilihKategori('Kue'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buatTileStatistik(
                  context: context,
                  ikon: Icons.favorite_rounded,
                  label: 'Favorit',
                  jumlah: totalFavorit,
                  warnaLatar: AppColors.terracottaSoft,
                  warnaIkon: AppColors.terracotta,
                  onTap: widget.onBukaFavorit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buatBagianMasakApa(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rekomendasi = _rekomendasiAktif;
    final adaData = widget.semuaResep.isNotEmpty;

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.terracottaSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shuffle_rounded,
                  size: 18,
                  color: AppColors.terracotta,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Masak Apa Hari Ini?',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.teks,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!adaData)
            Text(
              'Tambahkan resep terlebih dahulu untuk mendapatkan rekomendasi acak dari koleksi Anda.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.teksSekunder,
              ),
            )
          else if (rekomendasi == null) ...[
            Text(
              'Bingung ingin membuat apa? Pilih satu resep acak dari koleksi tersimpan Anda.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.teksSekunder,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pilihResepAcak,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.terracotta,
                side: const BorderSide(color: AppColors.terracotta),
                minimumSize: const Size(0, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.button),
                ),
              ),
              icon: const Icon(Icons.shuffle_rounded, size: 18),
              label: const Text('Pilih Resep'),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.garis),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rekomendasi.namaMasakan,
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.teks,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _latarKategori(rekomendasi.kategori),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _ikonKategori(rekomendasi.kategori),
                              size: 14,
                              color: AppColors.teks,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              rekomendasi.kategori,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.teks,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 15,
                            color: AppColors.teksSekunder,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${rekomendasi.waktuMasak} menit',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.teksSekunder,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pilihResepAcak,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.teks,
                      side: const BorderSide(color: AppColors.garis),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.button),
                      ),
                    ),
                    icon: const Icon(Icons.shuffle_rounded, size: 18),
                    label: const Text(
                      'Acak Lagi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => widget.onBukaDetail(rekomendasi),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text(
                      'Lihat Detail',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buatBagianTerbaru(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (widget.memuat) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (widget.gagal) {
      return GlassContainer(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 36, color: AppColors.hapus),
            const SizedBox(height: 12),
            Text(
              'Data gagal dimuat',
              style: textTheme.titleMedium?.copyWith(color: AppColors.teks),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: widget.onMuatUlang,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (widget.semuaResep.isEmpty) {
      return const GlassContainer(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: EmptyState(
          ikon: Icons.menu_book,
          judul: 'Belum ada data',
          pesan: 'Tekan "Tambah Resep" untuk menyimpan resep pertama Anda.',
        ),
      );
    }

    final terbaru = widget.semuaResep.reversed.take(3).toList();
    return Column(
      children: [
        for (var i = 0; i < terbaru.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          ResepCard(
            resep: terbaru[i],
            onTap: () => widget.onBukaDetail(terbaru[i]),
            onToggleFavorit: () => widget.onToggleFavorit(terbaru[i]),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const DapurkuLogo(size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        namaAplikasi,
                        style: textTheme.headlineSmall?.copyWith(
                          color: AppColors.teks,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Simpan Resep Favorit, Ciptakan Cerita di Setiap Sajian.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.teksSekunder,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buatBagianRingkasan(context),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: widget.onTambah,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Resep'),
            ),
            const SizedBox(height: 16),
            _buatBagianMasakApa(context),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Resep Terbaru',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.teks,
                    ),
                  ),
                ),
                if (widget.semuaResep.isNotEmpty)
                  TextButton(
                    onPressed: widget.onLihatSemua,
                    child: const Text('Lihat semua'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _buatBagianTerbaru(context),
          ],
        ),
      ),
    );
  }
}
