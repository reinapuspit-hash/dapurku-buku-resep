import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';

/// Wadah kaca ringan untuk gaya Elegant Glassmorphism — Warm Kitchen Edition.
///
/// Struktur layering:
/// - `Container` ber-`boxShadow` diletakkan di LUAR `ClipRRect` agar bayangan tidak terpotong.
/// - `BackdropFilter` hanya dipakai secara selektif ([pakaiBlur] default `false`) agar
///   daftar panjang `ListView.builder` tetap lancar di perangkat entry-level (Redmi 9A) & OPPO A57.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool pakaiBlur;
  final double sigmaBlur;
  final Color? warnaLatar;
  final Color? warnaLatarBawah;
  final Color? warnaBorder;
  final bool pakaiBayangan;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = AppRadii.card,
    this.pakaiBlur = false,
    this.sigmaBlur = 10,
    this.warnaLatar,
    this.warnaLatarBawah,
    this.warnaBorder,
    this.pakaiBayangan = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final atas = warnaLatar ?? AppColors.glassSurface;
    final bawah = warnaLatarBawah ?? AppColors.glassSurfaceLow;

    final permukaan = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [atas, bawah],
        ),
        border: Border.all(
          color: warnaBorder ?? AppColors.glassBorder,
          width: 1.2,
        ),
      ),
      child: child,
    );

    final isi = pakaiBlur
        ? ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigmaBlur, sigmaY: sigmaBlur),
              child: permukaan,
            ),
          )
        : permukaan;

    // Shadow diletakkan di luar ClipRRect agar bayangan lembut tetap terlihat utuh.
    final berbayang = Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: pakaiBayangan ? AppShadows.lembut : null,
      ),
      child: isi,
    );

    return pakaiBlur ? RepaintBoundary(child: berbayang) : berbayang;
  }
}

/// Latar kanvas Warm Kitchen dengan gradasi lembut warm cream, peach, dan sage
/// serta aksen radial halus (tanpa blur) agar permukaan kaca tampak nyata dan elegan.
class WarmKitchenBackground extends StatelessWidget {
  final Widget child;

  const WarmKitchenBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.52, 1.0],
                colors: [
                  AppColors.background,
                  AppColors.backgroundPeach,
                  AppColors.backgroundSage,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -70,
          right: -60,
          child: IgnorePointer(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.terracottaAccent.withValues(alpha: 0.22),
                    AppColors.terracottaAccent.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 220,
          left: -80,
          child: IgnorePointer(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.sageAccent.withValues(alpha: 0.22),
                    AppColors.sageAccent.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -60,
          right: -40,
          child: IgnorePointer(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.terracottaAccent.withValues(alpha: 0.16),
                    AppColors.terracottaAccent.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
