import 'package:flutter/material.dart';

class LedgerColors {
  LedgerColors._();

  static const primary = Color(0xFF58B719);
  static const ink = Color(0xFF202124);
  static const muted = Color(0xFF77808B);
  static const canvas = Color(0xFFF6F8F6);
  static const surface = Colors.white;
  static const surfaceSubtle = Color(0xFFF4F6F4);
  static const surfaceNeutral = Color(0xFFF0F1F3);
  static const surfaceNeutralSelected = Color(0xFFF0F2F0);
  static const surfacePanel = Color(0xFFF6F6F6);
  static const surfaceInfo = Color(0xFFF1F7FF);
  static const surfaceIconButton = Color(0xFFF3F4F5);
  static const border = Color(0xFFE5E8E5);
  static const borderStrong = Color(0xFFD8DED8);
  static const borderPanel = Color(0xFFE2E5E2);
  static const borderSoft = Color(0xFFE3E6E3);
  static const divider = Color(0xFFE9ECE9);
  static const dividerSoft = Color(0xFFEDEDED);
  static const dividerStrong = Color(0xFFF0F0F0);
  static const positive = Color(0xFF39A96B);
  static const positiveAccent = Color(0xFF39A77D);
  static const positiveBright = Color(0xFF24B783);
  static const positiveMint = Color(0xFF34CC96);
  static const positiveChart = Color(0xFF39C995);
  static const positiveChartLine = Color(0xFF48BD8A);
  static const positiveTab = Color(0xFF32A878);
  static const positiveSurface = Color(0xFFEAF6E5);
  static const positiveSurfaceLight = Color(0xFFEAF1E7);
  static const positiveSurfacePale = Color(0xFFEFF7EA);
  static const positiveSurfaceStrong = Color(0xFFEAFBE2);
  static const positiveSurfaceSubtle = Color(0xFFF0FFE9);
  static const positiveSurfaceAlt = Color(0xFFE7F0E2);
  static const positiveSurfaceSelected = Color(0xFFE3F4EB);
  static const positiveSurfaceAction = Color(0xFFE4F4ED);
  static const chartBlue = Color(0xFF448AFF);
  static const chartBlueLight = Color(0xFF83B7FF);
  static const chartCoral = Color(0xFFFF9E83);
  static const chartOrange = Color(0xFFFFA783);
  static const chartYellow = Color(0xFFFFC875);
  static const chartGrid = Color(0xFFEAEDEA);
  static const chartLabel = Color(0xFF99A2AE);
  static const chartStroke = Color(0xFFFFC19C);
  static const reportBlue = Color(0xFF4B80D0);
  static const reportBlueAlt = Color(0xFF427BCC);
  static const voucherBlue = Color(0xFF4387CF);
  static const blueAccent = Color(0xFF3887D8);
  static const reportTeal = Color(0xFF2E9E9A);
  static const reportGreen = Color(0xFF4C9D72);
  static const reportPurple = Color(0xFF8864CC);
  static const reportPurpleAlt = Color(0xFF855BD1);
  static const reportPink = Color(0xFFB66AC8);
  static const reportAmber = Color(0xFFDC9A32);
  static const reportOrange = Color(0xFFE29B2D);
  static const reportCoral = Color(0xFFE27655);
  static const warning = Color(0xFFE18A38);
  static const warningAlt = Color(0xFFE28B32);
  static const warningGold = Color(0xFFE29931);
  static const warningStrong = Color(0xFFFFB300);
  static const warningSurface = Color(0xFFFFF0EE);
  static const warningSurfaceAlt = Color(0xFFFFF1ED);
  static const error = Colors.red;
  static const errorAccent = Color(0xFFE54B4B);
  static const errorStrong = Color(0xFFE46B3A);
  static const errorAction = Color(0xFFE95B3D);
  static const deepOrange = Colors.deepOrange;
  static const balanceAssetSurface = Color(0xFFEEFBF2);
  static const iconMuted = Color(0xFF5C6570);
  static const mutedSoft = Color(0xFF8995A5);
  static const mutedGreen = Color(0xFF53614B);
  static const mutedGreenAlt = Color(0xFF8AA17E);
  static const neutralSurfaceAlt = Color(0xFFEFF2EF);
}

const brandGreen = LedgerColors.primary;
const ink = LedgerColors.ink;
const muted = LedgerColors.muted;
const canvas = LedgerColors.canvas;

ThemeData buildLedgerTheme() {
  final colorScheme = ColorScheme.fromSeed(seedColor: LedgerColors.primary)
      .copyWith(
        primary: LedgerColors.primary,
        surface: LedgerColors.surface,
        error: LedgerColors.error,
      );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: LedgerColors.canvas,
    colorScheme: colorScheme,
    fontFamily: 'Poppins',
    appBarTheme: const AppBarTheme(
      backgroundColor: LedgerColors.surface,
      foregroundColor: LedgerColors.ink,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LedgerColors.surfaceSubtle,
      hintStyle: const TextStyle(color: LedgerColors.muted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    cardTheme: CardThemeData(
      color: LedgerColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? LedgerColors.surface : LedgerColors.muted,
        );
      }),
      backgroundColor: LedgerColors.surface,
      indicatorColor: LedgerColors.primary.withValues(alpha: 0.82),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          color: selected ? LedgerColors.primary : LedgerColors.muted,
          fontSize: 10,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        );
      }),
    ),
  );
}

String formatRupees(double value) {
  final amount = value.toStringAsFixed(0);
  final isNegative = amount.startsWith('-');
  final digits = isNegative ? amount.substring(1) : amount;
  final formatted = digits.length <= 3
      ? digits
      : '${digits.substring(0, digits.length - 3).replaceAllMapped(RegExp(r'\B(?=(\d{2})+(?!\d))'), (_) => ',')},${digits.substring(digits.length - 3)}';
  return '\u20B9 ${isNegative ? '-' : ''}$formatted';
}
