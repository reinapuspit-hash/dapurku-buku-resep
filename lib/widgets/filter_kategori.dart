import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';
import '../utils/konstanta.dart';

class FilterKategori extends StatelessWidget {
  final String terpilih;
  final ValueChanged<String> onPilih;

  const FilterKategori({
    super.key,
    required this.terpilih,
    required this.onPilih,
  });

  IconData? _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Makanan':
        return Icons.restaurant;
      case 'Minuman':
        return Icons.local_cafe;
      case 'Kue':
        return Icons.cake;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pilihan = [semuaKategori, ...daftarKategori];
    final textTheme = Theme.of(context).textTheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (var i = 0; i < pilihan.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _buatChip(
                textTheme: textTheme,
                kategori: pilihan[i],
                aktif: terpilih == pilihan[i],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buatChip({
    required TextTheme textTheme,
    required String kategori,
    required bool aktif,
  }) {
    final ikon = _ikonKategori(kategori);
    final warnaTeks = aktif ? Colors.white : AppColors.teks;

    return ChoiceChip(
      avatar: ikon == null
          ? null
          : Icon(
              ikon,
              size: 16,
              color: aktif ? Colors.white : AppColors.sage,
            ),
      label: Text(kategori),
      selected: aktif,
      showCheckmark: false,
      selectedColor: AppColors.sage,
      backgroundColor: Colors.white.withValues(alpha: 0.88),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      side: BorderSide(
        color: aktif ? AppColors.sage : AppColors.garis,
      ),
      labelStyle: textTheme.labelLarge?.copyWith(
        color: warnaTeks,
        fontWeight: aktif ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (_) => onPilih(kategori),
    );
  }
}
