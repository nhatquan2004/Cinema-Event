import 'package:flutter/material.dart';

/// Centralized color definitions for the app.
class AppColors {
  // ========== PRIMARY COLORS ==========
  static const Color primaryYellow = Color(0xFFF7E14B);
  static const Color primaryPurple = Color(0xFF7A3FFD);

  static const Color primary = primaryYellow;
  static const Color secondary = primaryPurple;

  // ========== BACKGROUND ==========
  static const Color background = Color(0xFF191D2D);
  static const Color headerBackground = Color(0xFF101225);
  static const Color cardBackground = Color(0xFF23253C);

  // ========== TEXT ==========
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFBFC3CC);
  static const Color textTertiary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF4B5563);

  // ========== BORDERS / DIVIDER ==========
  static const Color border = Color(0xFF3A3A46);
  static const Color borderFocused = Color(0xFF7B1FA2);
  static const Color divider = Color(0xFF2D3748);

  // ========== UTILS ==========
  static const Color whiteSoft = Color(0xFFF5F5FB);
  static const Color posterPlaceholder = Color(0xFF374151);

  // ========== GRADIENTS ==========
  static const List<Color> backgroundGradient = [
    Color(0xFF1A1A2E),
    Color(0xFF16213E),
    Color(0xFF0F3460),
  ];

  // Fixed: Thêm kiểu dữ liệu List<Color> và sửa thành const
  static const List<Color> primaryGradient = [
    Color(0xFFE53935),
    Color(0xFFD32F2F)
  ];

  static const List<Color> secondaryGradient = [
    primaryPurple,
    Color(0xFF9D4EDD),
  ];
  static const List<Color> cardGradient = [
    Color(0xFF232453),
    Color(0xFF20223C),
  ];

  // ========== SHADOWS ==========
  static const Color shadowPrimary = Color(0x1AF7E14B);
  static const Color shadowSecondary = Color(0x1A7A3FFD);
  static const Color shadowDark = Color(0x40000000);

  // ========== STATE COLORS ==========
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // ========== CINEMA-SPECIFIC ==========
  static const Color genreAction = Color(0xFFDC2626);
  static const Color genreComedy = Color(0xFFF59E0B);
  static const Color genreDrama = Color(0xFF7C3AED);
  static const Color genreHorror = Color(0xFF1F2937);
  static const Color genreRomance = Color(0xFFEC4899);
  static const Color genreSciFi = Color(0xFF0891B2);

  static const Color ratingGold = Color(0xFFFFD700);
  static const Color ratingSilver = Color(0xFFC0C0C0);
  static const Color ratingBronze = Color(0xFFCD7F32);

  static const Color seatAvailable = Color(0xFF4B5563);
  static const Color seatSelected = primaryYellow;
  static const Color seatOccupied = Color(0xFFEF4444);
  static const Color seatVip = primaryPurple;

  static const Color starFilled = Color(0xFFFFD700);
  static const Color starEmpty = Color(0xFF4B5563);

  static const Color priceOriginal = textSecondary;
  static const Color priceDiscounted = error;
  static const Color priceFinal = primaryYellow;

  // ========== HELPERS ==========
  static Color applyOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }

  static Color get primaryLight => primary.withOpacity(0.10);
  static Color get primaryMedium => primary.withOpacity(0.30);
  static Color get primaryDark => primary.withOpacity(0.80);

  static Color get secondaryLight => secondary.withOpacity(0.10);
  static Color get secondaryMedium => secondary.withOpacity(0.30);
  static Color get secondaryDark => secondary.withOpacity(0.80);

  // ========== GRADIENT HELPERS ==========
  static LinearGradient get backgroundLinearGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: backgroundGradient,
      );
  static const Color inputBackground = Color(0xFF23232B);
  static const Color primaryBackground = Color(
    0xFF191D2D,
  ); // Ví dụ, giống background

  static LinearGradient get primaryLinearGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: primaryGradient,
      );

  static LinearGradient get secondaryLinearGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: secondaryGradient,
      );

  static LinearGradient get cardLinearGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: cardGradient,
      );
}
