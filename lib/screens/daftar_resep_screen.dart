import 'package:material_ui/material_ui.dart';

import '../models/resep.dart';
import '../utils/app_theme.dart';
import '../utils/konstanta.dart';
import '../utils/urutan_resep.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_kategori.dart';
import '../widgets/resep_card.dart';

class DaftarResepScreen extends StatefulWidget {
  final List<Resep> semuaResep;
  final bool memuat;
  final bool gagal;
  final String kategoriAktif;
  final ValueChanged<String> onUbahKategori;
  final VoidCallback onMuatUlang;
  final VoidCallback onTambah;
  final ValueChanged<Resep> onBukaDetail;
  final ValueChanged<Resep> onToggleFavorit;

  const DaftarResepScreen({
    super.key,
    required this.semuaResep,
    required this.memuat,
    required this.gagal,
    required this.kategoriAktif,
    required this.onUbahKategori,
    required this.onMuatUlang,
    required this.onTambah,
    required this.onBukaDetail,
    required this.onToggleFavorit,
  });

  @override
  State<DaftarResepScreen> createState() => _DaftarResepScreenState();
}

class _DaftarResepScreenState extends State<DaftarResepScreen> {
  final TextEditingController _pencarianController = TextEditingController();

  String _kataKunci = '';
  UrutanResep _urutan = UrutanResep.namaAZ;

  @override
  void dispose() {
    _pencarianController.dispose();
    super.dispose();
  }

  // Filter & pengurutan hanya mengubah tampilan, tidak mengubah data tersimpan.
  List<Resep> get _resepTampil {
    final kunci = _kataKunci.trim().toLowerCase();
    final tersaring = widget.semuaResep.where((r) {
      final cocokNama = r.namaMasakan.toLowerCase().contains(kunci);
      final cocokKategori = widget.kategoriAktif == semuaKategori ||
          r.kategori == widget.kategoriAktif;
      return cocokNama && cocokKategori;
    }).toList();
    return urutkanResep(tersaring, _urutan);
  }

  bool get _sedangDisaring =>
      _kataKunci.trim().isNotEmpty || widget.kategoriAktif != semuaKategori;

  void _resetSaringan() {
    _pencarianController.clear();
    setState(() => _kataKunci = '');
    widget.onUbahKategori(semuaKategori);
  }

  Widget _buatBarInfoDanUrut(int jumlahTampil) {
    final textTheme = Theme.of(context).textTheme;
    final teksJumlah = _sedangDisaring
        ? 'Menampilkan $jumlahTampil dari ${widget.semuaResep.length} resep'
        : '${widget.semuaResep.length} resep tersimpan';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              teksJumlah,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.teksSekunder,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<UrutanResep>(
            tooltip: 'Urutkan resep',
            initialValue: _urutan,
            onSelected: (pilihan) => setState(() => _urutan = pilihan),
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
              side: const BorderSide(color: AppColors.garis),
            ),
            itemBuilder: (context) => [
              for (final opsi in UrutanResep.values)
                PopupMenuItem<UrutanResep>(
                  value: opsi,
                  child: Row(
                    children: [
                      Icon(
                        opsi == _urutan
                            ? Icons.check_rounded
                            : Icons.sort_rounded,
                        size: 18,
                        color: opsi == _urutan
                            ? AppColors.terracotta
                            : AppColors.teksSekunder,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        opsi.label,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.teks,
                          fontWeight: opsi == _urutan
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(AppRadii.chip),
                border: Border.all(color: AppColors.garis),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.swap_vert_rounded,
                    size: 16,
                    color: AppColors.terracotta,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _urutan.labelSingkat,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.teks,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buatIsi(List<Resep> tampil) {
    if (widget.memuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.gagal) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 40,
                color: AppColors.hapus,
              ),
              const SizedBox(height: 16),
              Text(
                'Data gagal dimuat',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.teks,
                    ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: widget.onMuatUlang,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.semuaResep.isEmpty) {
      return const EmptyState(
        ikon: Icons.menu_book,
        judul: 'Belum ada data',
        pesan: 'Tekan "Tambah Resep" untuk menyimpan resep pertama Anda.',
      );
    }

    if (tampil.isEmpty) {
      return EmptyState(
        ikon: Icons.search_off,
        judul: 'Resep tidak ditemukan',
        pesan: 'Coba ubah kata kunci atau pilih kategori lain.',
        aksi: TextButton.icon(
          onPressed: _resetSaringan,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Reset pencarian & filter'),
        ),
      );
    }

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 168),
      itemCount: tampil.length,
      itemBuilder: (context, index) {
        final resep = tampil[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ResepCard(
            resep: resep,
            onTap: () => widget.onBukaDetail(resep),
            onToggleFavorit: () => widget.onToggleFavorit(resep),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tampil = _resepTampil;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Semua Resep'),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: TextField(
                controller: _pencarianController,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _kataKunci = value),
                decoration: InputDecoration(
                  hintText: 'Cari nama resep...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.teksSekunder,
                  ),
                  suffixIcon: _kataKunci.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _pencarianController.clear();
                            setState(() => _kataKunci = '');
                          },
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.teksSekunder,
                          ),
                        )
                      : null,
                ),
              ),
            ),
            FilterKategori(
              terpilih: widget.kategoriAktif,
              onPilih: widget.onUbahKategori,
            ),
            if (widget.semuaResep.isNotEmpty && !widget.memuat && !widget.gagal)
              _buatBarInfoDanUrut(tampil.length),
            const SizedBox(height: 4),
            Expanded(child: _buatIsi(tampil)),
          ],
        ),
      ),
    );
  }
}
