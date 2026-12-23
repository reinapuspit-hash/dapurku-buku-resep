import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';

/// Tombol favorit reusable dengan animasi scale halus bawaan Flutter.
/// Mempertahankan tooltip dan area sentuh minimal 44×44 untuk aksesibilitas.
class FavoritButton extends StatelessWidget {
  final bool favorit;
  final VoidCallback? onPressed;
  final Color? warnaTidakAktif;

  const FavoritButton({
    super.key,
    required this.favorit,
    required this.onPressed,
    this.warnaTidakAktif,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: favorit ? 'Hapus dari favorit' : 'Tambah ke favorit',
      constraints: const BoxConstraints(
        minWidth: 44,
        minHeight: 44,
      ),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: Icon(
          favorit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey<bool>(favorit),
          color: favorit
              ? AppColors.terracotta
              : (warnaTidakAktif ?? AppColors.teksSekunder),
        ),
      ),
    );
  }
}
