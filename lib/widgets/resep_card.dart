import 'package:material_ui/material_ui.dart';

import '../models/resep.dart';
import '../utils/app_theme.dart';
import 'favorit_button.dart';

/// Kartu resep bergaya Warm Kitchen tanpa BackdropFilter agar scroll ListView
/// tetap ringan pada perangkat spesifikasi rendah (Redmi 9A / Android 10).
class ResepCard extends StatelessWidget {
  final Resep resep;
  final VoidCallback? onTap;
  final VoidCallback? onToggleFavorit;

  const ResepCard({
    super.key,
    required this.resep,
    this.onTap,
    this.onToggleFavorit,
  });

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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final gaya = _gayaKategori(resep.kategori);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.card),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.70),
            Colors.white.withValues(alpha: 0.48),
          ],
        ),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1.2,
        ),
        boxShadow: AppShadows.lembut,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: gaya.latar,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(gaya.ikon, color: gaya.warnaIkon, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resep.namaMasakan,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.teks,
                          height: 1.25,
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
                              color: gaya.latar,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              resep.kategori,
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
                                size: 15,
                                color: AppColors.teksSekunder,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${resep.waktuMasak} menit',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.teksSekunder,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onToggleFavorit != null)
                  FavoritButton(
                    favorit: resep.favorit,
                    onPressed: onToggleFavorit,
                  )
                else if (onTap != null)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: Icon(
                      Icons.chevron_right,
                      color: AppColors.teksSekunder,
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
