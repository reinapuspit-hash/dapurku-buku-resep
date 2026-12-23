import 'package:material_ui/material_ui.dart';

import '../models/resep.dart';
import '../utils/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/resep_card.dart';

class FavoritScreen extends StatelessWidget {
  final List<Resep> semuaResep;
  final bool memuat;
  final bool gagal;
  final VoidCallback onMuatUlang;
  final ValueChanged<Resep> onBukaDetail;
  final ValueChanged<Resep> onToggleFavorit;

  const FavoritScreen({
    super.key,
    required this.semuaResep,
    required this.memuat,
    required this.gagal,
    required this.onMuatUlang,
    required this.onBukaDetail,
    required this.onToggleFavorit,
  });

  Widget _buatIsi(BuildContext context) {
    if (memuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (gagal) {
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
                onPressed: onMuatUlang,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final favorit = semuaResep.where((r) => r.favorit).toList();
    if (favorit.isEmpty) {
      return const EmptyState(
        ikon: Icons.favorite_outline,
        judul: 'Belum ada resep favorit',
        pesan: 'Tandai resep kesukaan Anda agar mudah ditemukan di sini.',
      );
    }

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      itemCount: favorit.length,
      itemBuilder: (context, index) {
        final resep = favorit[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ResepCard(
            resep: resep,
            onTap: () => onBukaDetail(resep),
            onToggleFavorit: () => onToggleFavorit(resep),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Favorit'),
      ),
      body: SafeArea(
        bottom: false,
        child: _buatIsi(context),
      ),
    );
  }
}
