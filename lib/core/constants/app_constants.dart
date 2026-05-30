import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'TripNest';
  static const String tagline = 'Travel together. Split smarter.';
  static const String subtitle = 'Plan trips, track expenses and settle instantly.';

  // Colors — Premium palette
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color primaryPurpleDark = Color(0xFF5B21B6);
  static const Color primaryPurpleLight = Color(0xFFA78BFA);
  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentOrange = Color(0xFFF97316);
  static const Color backgroundWhite = Color(0xFFF8F7FC);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color surfaceGrey = Color(0xFFF1F5F9);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color infoBlue = Color(0xFF3B82F6);

  // Dark theme colors
  static const Color darkBg = Color(0xFF0F172A);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkSurface = Color(0xFF1E293B);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF9333EA), Color(0xFFA855F7)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient purplePinkGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient oceanGradient = LinearGradient(
    colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient forestGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Border Radius — Premium rounded
  static const double radiusSmall = 14.0;
  static const double radiusMedium = 20.0;
  static const double radiusLarge = 24.0;
  static const double radiusXL = 28.0;

  // Shadows
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 20,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> get mediumShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 30,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> get purpleShadow => [
    BoxShadow(
      color: primaryPurple.withValues(alpha: 0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];

  // Dark theme shadows
  static List<BoxShadow> get darkSoftShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.2),
      blurRadius: 20,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  // Placeholder Images
  static const String baliImage = 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800';
  static const String manaliImage = 'https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?w=800';
  static const String dubaiImage = 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800';
  static const String positanoImage = 'https://images.unsplash.com/photo-1534113414509-0eec2bfb493f?w=800';
  static const String santoriniImage = 'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?w=800';
  static const String maldivesImage = 'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=800';
  static const String onboardingImage = 'https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=800';
  static const String beachImage = 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800';
  static const String mountainImage = 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800';
  static const String cityImage = 'https://images.unsplash.com/photo-1449824913935-59a10b8d2000?w=800';

  // Category Icons
  static const Map<String, IconData> categoryIcons = {
    'Food': Icons.restaurant_rounded,
    'Transport': Icons.directions_car_rounded,
    'Stay': Icons.hotel_rounded,
    'Shopping': Icons.shopping_bag_rounded,
    'Activities': Icons.attractions_rounded,
    'Others': Icons.more_horiz_rounded,
  };

  // Category Colors
  static const Map<String, Color> categoryColors = {
    'Food': Color(0xFFF97316),
    'Transport': Color(0xFF3B82F6),
    'Stay': Color(0xFF8B5CF6),
    'Shopping': Color(0xFFEC4899),
    'Activities': Color(0xFF10B981),
    'Others': Color(0xFF64748B),
  };
}
