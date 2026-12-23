import 'package:material_ui/material_ui.dart';

import '../models/resep.dart';
import '../services/resep_storage.dart';
import '../utils/app_theme.dart';
import '../utils/konstanta.dart';
import '../widgets/glass_container.dart';
import 'beranda_screen.dart';
import 'daftar_resep_screen.dart';
import 'detail_resep_screen.dart';
import 'favorit_screen.dart';
import 'form_resep_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final ResepStorage _storage = ResepStorage();
  final Set<String> _idFavoritDiproses = {};

  int _indeksTab = 0;
  String _kategoriFilter = semuaKategori;
  List<Resep> _semuaResep = [];
  bool _memuat = true;
  bool _gagal = false;

  @override
  void initState() {
    super.initState();
    _muatResep();
  }

  Future<void> _muatResep() async {
    setState(() {
      _memuat = true;
      _gagal = false;
    });

    try {
      final daftar = await _storage.ambilSemua();
      if (!mounted) return;
      setState(() {
        _semuaResep = daftar;
        _memuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _gagal = true;
        _memuat = false;
      });
    }
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  Future<void> _bukaTambah() async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final hasil = await Navigator.push<Resep>(
      context,
      MaterialPageRoute(builder: (context) => const FormResepScreen()),
    );
    if (hasil == null || !mounted) return;
    await _muatResep();
    if (!mounted) return;
    _tampilkanPesan('Resep berhasil ditambahkan');
  }

  Future<void> _bukaDetail(Resep resep) async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final dihapus = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => DetailResepScreen(resep: resep)),
    );
    if (!mounted) return;
    await _muatResep(); // selalu muat ulang: resep mungkin diubah atau dihapus
    if (!mounted) return;
    if (dihapus == true) _tampilkanPesan('Resep berhasil dihapus');
  }

  Future<void> _toggleFavorit(Resep resep) async {
    // Proteksi double tap per ID agar dua proses simpan tidak saling menimpa.
    if (_idFavoritDiproses.contains(resep.id)) return;
    _idFavoritDiproses.add(resep.id);

    final terbaru = resep.copyWith(favorit: !resep.favorit);
    try {
      await _storage.ubah(terbaru);
      if (!mounted) return;
      setState(() {
        final indeks = _semuaResep.indexWhere((r) => r.id == terbaru.id);
        if (indeks != -1) {
          _semuaResep[indeks] = terbaru;
        }
      });
      ScaffoldMessenger.of(context).clearSnackBars();
      _tampilkanPesan(
        terbaru.favorit
            ? 'Resep berhasil ditambahkan ke favorit'
            : 'Resep berhasil dihapus dari favorit',
      );
    } catch (_) {
      if (!mounted) return;
      _tampilkanPesan('Gagal memperbarui favorit. Coba lagi.');
    } finally {
      _idFavoritDiproses.remove(resep.id);
    }
  }

  void _bukaKategori(String kategori) {
    setState(() {
      _kategoriFilter = kategori;
      _indeksTab = 1;
    });
  }

  void _bukaFavorit() {
    setState(() => _indeksTab = 2);
  }

  Widget _buatItemNav({
    required int indeks,
    required IconData ikon,
    required IconData ikonAktif,
    required String label,
  }) {
    final aktif = _indeksTab == indeks;
    final warnaIkon = aktif ? AppColors.terracotta : AppColors.teksSekunder;
    final warnaTeks = aktif ? AppColors.teks : AppColors.teksSekunder;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _indeksTab = indeks),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: aktif ? AppColors.terracottaSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(aktif ? ikonAktif : ikon, size: 22, color: warnaIkon),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: warnaTeks,
                      fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buatNavBar() {
    // Satu-satunya lapisan blur pada halaman utama agar tetap ringan di Redmi 9A.
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: GlassContainer(
          pakaiBlur: true,
          sigmaBlur: 11,
          borderRadius: AppRadii.nav,
          warnaLatar: Colors.white.withValues(alpha: 0.62),
          warnaLatarBawah: Colors.white.withValues(alpha: 0.44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              _buatItemNav(
                indeks: 0,
                ikon: Icons.home_outlined,
                ikonAktif: Icons.home_rounded,
                label: 'Beranda',
              ),
              const SizedBox(width: 4),
              _buatItemNav(
                indeks: 1,
                ikon: Icons.menu_book_outlined,
                ikonAktif: Icons.menu_book_rounded,
                label: 'Semua Resep',
              ),
              const SizedBox(width: 4),
              _buatItemNav(
                indeks: 2,
                ikon: Icons.favorite_outline,
                ikonAktif: Icons.favorite_rounded,
                label: 'Favorit',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WarmKitchenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: IndexedStack(
          index: _indeksTab,
          children: [
            BerandaScreen(
              semuaResep: _semuaResep,
              memuat: _memuat,
              gagal: _gagal,
              onMuatUlang: _muatResep,
              onTambah: _bukaTambah,
              onBukaDetail: _bukaDetail,
              onToggleFavorit: _toggleFavorit,
              onLihatSemua: () => _bukaKategori(semuaKategori),
              onPilihKategori: _bukaKategori,
              onBukaFavorit: _bukaFavorit,
            ),
            DaftarResepScreen(
              semuaResep: _semuaResep,
              memuat: _memuat,
              gagal: _gagal,
              kategoriAktif: _kategoriFilter,
              onUbahKategori: (kategori) {
                setState(() => _kategoriFilter = kategori);
              },
              onMuatUlang: _muatResep,
              onTambah: _bukaTambah,
              onBukaDetail: _bukaDetail,
              onToggleFavorit: _toggleFavorit,
            ),
            FavoritScreen(
              semuaResep: _semuaResep,
              memuat: _memuat,
              gagal: _gagal,
              onMuatUlang: _muatResep,
              onBukaDetail: _bukaDetail,
              onToggleFavorit: _toggleFavorit,
            ),
          ],
        ),
        floatingActionButton: _indeksTab == 1
            ? FloatingActionButton.extended(
                onPressed: _bukaTambah,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Resep'),
              )
            : null,
        bottomNavigationBar: _buatNavBar(),
      ),
    );
  }
}
