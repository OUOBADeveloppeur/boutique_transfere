import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppColors {
  // Palette Lin naturel, Argile douce et Vert Sauge apaisant
  static const Color background = Color(0xFFFAF8F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFF5F1EA);
  static const Color border = Color(0xFFEAE3D7);

  // Écriture chaleureuse et très lisible (sans noir dur)
  static const Color ink = Color(0xFF25221E);
  static const Color inkMuted = Color(0xFF6B635A);
  static const Color inkSubtle = Color(0xFF948B80);

  // Couleurs principales rassurantes
  static const Color primary = Color(0xFF1D634D);
  static const Color primaryBright = Color(0xFF247A5F);
  static const Color adminAccent = Color(0xFF1D634D);
  static const Color adminSoft = Color(0xFFE9F5F0);

  // Couleurs métiers douces
  static const Color deposit = Color(0xFF1B7A58);
  static const Color depositSoft = Color(0xFFEAF6F0);
  static const Color withdrawal = Color(0xFFC46824);
  static const Color withdrawalSoft = Color(0xFFFDF2E8);
  static const Color cashVault = Color(0xFF1F7A53);
  static const Color cashVaultSoft = Color(0xFFEBF7F1);
  static const Color danger = Color(0xFFC93B3B);
  static const Color dangerSoft = Color(0xFFFDEEEE);

  // Opérateurs harmonisés et élégants
  static const Color orangeBrand = Color(0xFFEB641C);
  static const Color orangeSoft = Color(0xFFFFF2EA);

  static const Color moovBrand = Color(0xFF1967D2);
  static const Color moovSoft = Color(0xFFEDF4FE);

  static const Color telecelBrand = Color(0xFFD63355);
  static const Color telecelSoft = Color(0xFFFFF0F3);

  static Color networkColor(String id) {
    switch (id.toLowerCase()) {
      case 'orange':
        return orangeBrand;
      case 'moov':
        return moovBrand;
      case 'telecel':
        return telecelBrand;
      default:
        return primary;
    }
  }

  static Color networkSoftColor(String id) {
    switch (id.toLowerCase()) {
      case 'orange':
        return orangeSoft;
      case 'moov':
        return moovSoft;
      case 'telecel':
        return telecelSoft;
      default:
        return adminSoft;
    }
  }

  static List<Color> networkGradient(String id) {
    switch (id.toLowerCase()) {
      case 'orange':
        return const [Color(0xFFEB641C), Color(0xFFC95012)];
      case 'moov':
        return const [Color(0xFF1967D2), Color(0xFF124EA3)];
      case 'telecel':
        return const [Color(0xFFD63355), Color(0xFFA8223F)];
      default:
        return const [Color(0xFF1D634D), Color(0xFF154A39)];
    }
  }

  static String networkTagline(String id) {
    switch (id.toLowerCase()) {
      case 'orange':
        return 'Orange Money • Code *144#';
      case 'moov':
        return 'Moov Money • Code *155#';
      case 'telecel':
        return 'Telecel Money • Code *166#';
      default:
        return 'Mobile Money';
    }
  }

  static String? detectNetworkFromPhone(String rawPhone) {
    String cleaned = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.startsWith('226') && cleaned.length > 3) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.length < 2) return null;
    final prefix = cleaned.substring(0, 2);

    const orangePrefixes = {
      '05', '06', '07',
      '54', '55', '56', '57',
      '64', '65', '66', '67',
      '74', '75', '76', '77',
    };
    const moovPrefixes = {
      '01', '02', '03',
      '51', '52', '53',
      '60', '61', '62', '63',
      '70', '71', '72', '73',
    };
    const telecelPrefixes = {
      '58', '68', '69', '78', '79',
    };

    if (orangePrefixes.contains(prefix)) return 'orange';
    if (moovPrefixes.contains(prefix)) return 'moov';
    if (telecelPrefixes.contains(prefix)) return 'telecel';
    return null;
  }
}

class AppFormatters {
  static final NumberFormat _fcfaFormat = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'FCFA',
    decimalDigits: 0,
  );

  static String fcfa(double amount) {
    return _fcfaFormat.format(amount.round());
  }

  static String compactFcfa(double amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000) {
      return '$sign${(abs / 1000000).toStringAsFixed(1)}M FCFA';
    }
    if (abs >= 100000) {
      return '$sign${(abs / 1000).toStringAsFixed(0)}k FCFA';
    }
    return fcfa(amount);
  }

  static String humanDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final timeStr = "${date.hour.toString().padLeft(2, '0')}h${date.minute.toString().padLeft(2, '0')}";

    if (target == today) {
      return "Aujourd'hui à $timeStr";
    } else if (target == today.subtract(const Duration(days: 1))) {
      return 'Hier à $timeStr';
    }
    return '${DateFormat('d MMM', 'fr_FR').format(date)} à $timeStr';
  }

  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  static String friendlyDayMood(int txTodayCount) {
    if (txTodayCount == 0) {
      return 'Prêt pour une belle journée tranquille au guichet ☀️';
    } else if (txTodayCount == 1) {
      return '1 client déjà accompagné aujourd\'hui';
    } else {
      return '$txTodayCount clients accompagnés avec soin aujourd\'hui';
    }
  }
}

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.orangeBrand,
      surface: AppColors.surface,
      error: AppColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: AppColors.ink),
        bodyMedium: TextStyle(fontSize: 15, height: 1.5, color: AppColors.ink),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 68,
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        labelStyle: const TextStyle(color: AppColors.inkMuted, fontSize: 15),
        hintStyle: const TextStyle(color: AppColors.inkSubtle, fontSize: 15),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(fontSize: 15, color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
