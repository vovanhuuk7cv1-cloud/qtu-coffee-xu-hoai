import 'package:material_ui/material_ui.dart';

/// Bảng màu của QTU Coffee.
abstract final class MauSac {
  static const nauDam = Color(0xFF4E2F23);
  static const kem = Color(0xFFF8F4EF);
  static const trangKem = Color(0xFFFFFCF7);
  static const hongDao = Color(0xFFFFDACC);
  static const be = Color(0xFFE8CBA8);
  static const beNhat = Color(0xFFE6D9C9);
  static const vien = Color(0xFFE8DACD);
  static const chuPhu = Color(0xFF75675F);
}

/// Chủ đề sáng và tối. Màn hình lấy màu qua Theme.of(context).colorScheme
/// nên tự đổi theo chế độ sáng/tối.
abstract final class AppTheme {
  static final sang = _tao(
    ColorScheme.fromSeed(seedColor: MauSac.nauDam).copyWith(
      primary: MauSac.nauDam,
      onPrimary: Colors.white,
      primaryContainer: MauSac.hongDao,
      onPrimaryContainer: const Color(0xFF2C150C),
      secondaryContainer: MauSac.beNhat,
      onSecondaryContainer: const Color(0xFF2C150C),
      surface: MauSac.kem,
      onSurface: const Color(0xFF2C1D17),
      surfaceContainerLow: MauSac.trangKem,
      onSurfaceVariant: MauSac.chuPhu,
      outlineVariant: MauSac.vien,
    ),
  );

  static final toi = _tao(
    ColorScheme.fromSeed(seedColor: MauSac.nauDam, brightness: Brightness.dark),
  );

  static ThemeData _tao(ColorScheme mau) {
    final boTron = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    OutlineInputBorder vien(Color c, [double day = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: day),
    );

    return ThemeData(
      colorScheme: mau,
      scaffoldBackgroundColor: mau.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: mau.surface,
        foregroundColor: mau.primary,
      ),
      cardTheme: CardThemeData(
        color: mau.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: mau.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: mau.surfaceContainerLow,
        enabledBorder: vien(mau.outlineVariant),
        focusedBorder: vien(mau.primary, 2),
        errorBorder: vien(mau.error),
        focusedErrorBorder: vien(mau.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: boTron,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: mau.surfaceContainerLow,
        selectedColor: mau.primaryContainer,
        side: BorderSide(color: mau.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: mau.surfaceContainerLow,
        indicatorColor: mau.secondaryContainer,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
