import 'package:material_ui/material_ui.dart';

/// Palet warna Elegant Glassmorphism — Warm Kitchen Edition (Dapurku).
/// Pasangan warna teks & tombol utama sudah diverifikasi memenuhi kontras WCAG AA (>= 4.5:1).
class AppColors {
  // Latar dan permukaan
  static const Color background = Color(0xFFF7F2E8); // Warm Cream
  static const Color backgroundPeach = Color(0xFFF4E6DA); // Soft Peach Ivory
  static const Color backgroundSage = Color(0xFFE6EEE2); // Soft Sage Mist
  static const Color surface = Color(0xFFFFFFFF); // White
  static const Color glassSurface = Color(0x99FFFFFF); // Frosted white (~60%)
  static const Color glassSurfaceLow = Color(0x6BFFFFFF); // Frosted white (~42%)
  static const Color glassBorder = Color(0xD9FFFFFF); // Border kaca putih tipis (~85%)

  // Terracotta (aksen visual #C8795B + shade aksesibel #B2533A untuk teks putih >= 5:1)
  static const Color terracotta = Color(0xFFB2533A);
  static const Color terracottaAccent = Color(0xFFC8795B);
  static const Color terracottaSoft = Color(0xFFF4E4DC);

  // Sage Green (aksen visual #82947C + shade aksesibel #5B7553 untuk teks putih >= 5:1)
  static const Color sage = Color(0xFF5B7553);
  static const Color sageAccent = Color(0xFF82947C);
  static const Color sageMuda = Color(0xFFE5EBE1); // Soft Sage

  // Aksen kategori Kue (kontras ikon #8B6240 di #F3ECE0 = 4.56:1)
  static const Color kueSoft = Color(0xFFF3ECE0);
  static const Color kueAccent = Color(0xFF8B6240);

  // Teks dan garis
  static const Color teks = Color(0xFF39342F); // Dark Brown (11.3:1 di Warm Ivory)
  static const Color teksSekunder = Color(0xFF6F605A); // Aksesibel (>= 5.5:1 di Warm Ivory)
  static const Color teksMuted = Color(0xFF827A71); // Dekorasi / ikon non-teks kecil
  static const Color garis = Color(0xFFE7DDD2); // Border netral hangat
  static const Color hapus = Color(0xFFB3261E); // Aksi hapus & error (>= 5.5:1 dgn putih)
}

class AppRadii {
  static const double chip = 20;
  static const double field = 14;
  static const double button = 14;
  static const double card = 20;
  static const double nav = 24;
}

class AppShadows {
  /// Bayangan halus untuk kartu dan permukaan kaca tanpa membebani GPU rendah.
  static List<BoxShadow> get lembut => [
        BoxShadow(
          color: AppColors.teks.withValues(alpha: 0.07),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: AppColors.terracottaAccent.withValues(alpha: 0.04),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];
}

ThemeData buatTema() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadii.field),
    borderSide: const BorderSide(color: AppColors.garis),
  );
  final focusedBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadii.field),
    borderSide: const BorderSide(color: AppColors.terracotta, width: 1.5),
  );
  final errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadii.field),
    borderSide: const BorderSide(color: AppColors.hapus),
  );
  final focusedErrorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadii.field),
    borderSide: const BorderSide(color: AppColors.hapus, width: 1.5),
  );

  final baseText = ThemeData.light().textTheme.apply(
        bodyColor: AppColors.teks,
        displayColor: AppColors.teks,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.terracotta,
      primary: AppColors.terracotta,
      onPrimary: Colors.white,
      secondary: AppColors.sage,
      onSecondary: Colors.white,
      surface: AppColors.background,
      onSurface: AppColors.teks,
      error: AppColors.hapus,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: baseText.copyWith(
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: AppColors.teks,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: AppColors.teks,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.teks,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        color: AppColors.teks,
        height: 1.45,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        color: AppColors.teks,
        height: 1.4,
      ),
      bodySmall: baseText.bodySmall?.copyWith(
        color: AppColors.teksSekunder,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.teks,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.teks,
        fontSize: 21,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.glassSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: AppColors.garis.withValues(alpha: 0.9)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.88),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.teksSekunder),
      labelStyle: const TextStyle(color: AppColors.teksSekunder),
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
      errorBorder: errorBorder,
      focusedErrorBorder: focusedErrorBorder,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.terracotta,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.terracotta,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.terracotta,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.teks,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.garis,
      thickness: 1,
      space: 1,
    ),
  );
}
