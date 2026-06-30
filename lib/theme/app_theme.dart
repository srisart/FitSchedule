import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF6C63FF);
  static const primaryDark = Color(0xFF534AB7);
  static const secondary = Color(0xFFFF6584);
  static const success = Color(0xFF2ECC71);
  static const successDark = Color(0xFF1A8A50);
  static const warning = Color(0xFFF39C12);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF5F5F5);
  static const onSurface = Color(0xFF2D2D2D);
  static const muted = Color(0xFF9E9E9E);
  static const textSecondary = Color(0xFF6B6B7B);
  static const border = Color(0xFFE8E8F0);
  static const progressTrack = Color(0xFFE8E8F0);
  static const badgeTodayBg = Color(0xFFEEEDFE);
  static const badgeDoneBg = Color(0xFFD4F4E8);
  static const barLight = Color(0xFFD3CFF8);
  static const streakBg = Color(0xFFFFF3E8);
  static const streakBorder = Color(0xFFF0B96B);
  static const streakIcon = Color(0xFFE87C1E);
  static const streakText = Color(0xFF7A4E0A);
}

class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

ThemeData buildAppTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w500,
        fontSize: 18,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      color: AppColors.surface,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 44),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.primary, width: 1),
        foregroundColor: AppColors.primary,
        minimumSize: const Size(double.infinity, 44),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 4,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.muted,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      unselectedLabelStyle: TextStyle(fontSize: 11),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 0.5,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: AppColors.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: AppColors.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        color: AppColors.muted,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: AppColors.onSurface,
      ),
    ),
  );
}

const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const dayNamesShort = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
const dayNamesFull = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const muscleGroupLabels = {
  'chest': 'Dada',
  'back': 'Punggung',
  'legs': 'Kaki',
  'shoulders': 'Bahu',
  'arms': 'Lengan',
  'core': 'Core',
  'cardio': 'Cardio',
};

const muscleGroupColors = {
  'chest': Color(0xFF6C63FF),
  'back': Color(0xFF3498DB),
  'legs': Color(0xFF2ECC71),
  'shoulders': Color(0xFFF39C12),
  'arms': Color(0xFFFF6584),
  'core': Color(0xFF9B59B6),
  'cardio': Color(0xFFE74C3C),
};

const muscleGroupChipStyles = {
  'chest': (bg: Color(0xFFFDE8E8), fg: Color(0xFF8A1C1C)),
  'back': (bg: Color(0xFFE8EDF8), fg: Color(0xFF1C3A8A)),
  'legs': (bg: Color(0xFFE8F5E8), fg: Color(0xFF1A6E1A)),
  'shoulders': (bg: Color(0xFFEEEDFE), fg: Color(0xFF534AB7)),
  'arms': (bg: Color(0xFFFDE8E8), fg: Color(0xFF8A1C1C)),
  'core': (bg: Color(0xFFF0F0F5), fg: Color(0xFF6B6B7B)),
  'cardio': (bg: Color(0xFFE8F5E8), fg: Color(0xFF1A6E1A)),
};

String formatActiveDays(List<int> days) {
  if (days.isEmpty) return '-';
  final sorted = List<int>.from(days)..sort();
  return sorted.map((d) => dayNames[d - 1]).join(' · ');
}

String formatDateIndonesian(DateTime date) {
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${dayNamesFull[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatDuration(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  if (h > 0) {
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

String formatCalories(int calories) {
  if (calories >= 1000) {
    return '${(calories / 1000).toStringAsFixed(1)}k';
  }
  return '$calories';
}

BoxDecoration wireframeCardDecoration({double radius = 12}) {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border, width: 0.5),
  );
}
