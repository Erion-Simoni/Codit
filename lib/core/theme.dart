import 'package:flutter/material.dart';

// Dark Theme Colors (existing dark blue)
const Color kPrimaryDark = Color(0xFF8B5CF6); // Vivid purple
const Color kAccentDark = Color(0xFFEC4899); // Pink accent
const Color kSurfaceDark = Color(0xFF0F172A); // Dark navy background
const Color kCardDark = Color(0xFF1E293B); // Lighter navy for cards
const Color kTextDark = Colors.white; // White text
const Color kGreyDark = Color(0xFF94A3B8); // Muted slate text

// Light Theme Colors (new)
const Color kPrimaryLight = Color(0xFF3B82F6); // Light blue from app icon
const Color kAccentLight = Color(0xFF60A5FA); // Lighter blue accent
const Color kSurfaceLight = Colors.white; // White background
const Color kCardLight =
    Color(0xFFF1F5F9); // Slightly darker gray for better contrast
const Color kTextLight =
    Color(0xFF0F172A); // Darker navy for better text visibility
const Color kGreyLight = Color(0xFF475569); // Darker gray for muted text

// Legacy exports for backward compatibility
const Color kPrimary = kPrimaryDark;
const Color kAccent = kAccentDark;
const Color kSurface = kSurfaceDark;
const Color kCard = kCardDark;
const Color kDark = Colors.white;
const Color kGrey = kGreyDark;

final ThemeData appLightTheme = ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,
  colorScheme: const ColorScheme.light(
    primary: kPrimaryLight,
    secondary: kAccentLight,
    surface: kSurfaceLight,
    onPrimary: Colors.white,
    onSecondary: kTextLight,
    onSurface: kTextLight,
  ),
  scaffoldBackgroundColor: kSurfaceLight,
  cardColor: kCardLight,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.black87),
    titleTextStyle: TextStyle(
      color: Colors.black87,
      fontWeight: FontWeight.w700,
      fontSize: 20,
      letterSpacing: -0.3,
    ),
    surfaceTintColor: Colors.transparent,
  ),
  listTileTheme: const ListTileThemeData(
    textColor: Colors.black87,
    iconColor: Colors.black54,
  ),
  dividerTheme: const DividerThemeData(
    color: Color(0xFFE2E8F0),
    thickness: 1,
    space: 1,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF1F5F9),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
    prefixIconColor: const Color(0xFF64748B),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: kPrimaryLight,
    unselectedItemColor: kGreyLight,
    elevation: 8,
    type: BottomNavigationBarType.fixed,
    selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
    unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: kCardLight,
    selectedColor: kPrimaryLight.withOpacity(0.12),
    labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    side: const BorderSide(color: Color(0xFFE2E8F0)),
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(
        color: kTextLight,
        fontWeight: FontWeight.w800,
        fontSize: 32,
        letterSpacing: -0.5),
    headlineSmall: TextStyle(
        color: kTextLight,
        fontWeight: FontWeight.w700,
        fontSize: 22,
        letterSpacing: -0.3),
    titleLarge:
        TextStyle(color: kTextLight, fontWeight: FontWeight.w700, fontSize: 18),
    titleMedium:
        TextStyle(color: kTextLight, fontWeight: FontWeight.w600, fontSize: 15),
    bodyLarge: TextStyle(color: kTextLight, fontSize: 15, height: 1.6),
    bodyMedium: TextStyle(color: kGreyLight, fontSize: 13),
    labelSmall:
        TextStyle(color: kGreyLight, fontSize: 11, fontWeight: FontWeight.w500),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPrimaryLight,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0,
      textStyle: const TextStyle(
          fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Inter'),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: kPrimaryLight,
      side: const BorderSide(color: kPrimaryLight),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
          fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Inter'),
    ),
  ),
  fontFamily: 'Inter',
);

final ThemeData appDarkTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  colorScheme: const ColorScheme.dark(
    primary: kPrimaryDark,
    secondary: kAccentDark,
    surface: kSurfaceDark,
    onPrimary: Colors.white,
    onSurface: kTextDark,
  ),
  scaffoldBackgroundColor: kSurfaceDark,
  cardColor: kCardDark,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      fontSize: 20,
      letterSpacing: -0.3,
    ),
    surfaceTintColor: Colors.transparent,
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: kCardDark,
    selectedItemColor: kPrimaryDark,
    unselectedItemColor: kGreyDark,
    elevation: 0,
    type: BottomNavigationBarType.fixed,
    selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
    unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: kCardDark,
    selectedColor: kPrimaryDark.withOpacity(0.12),
    labelStyle: const TextStyle(
        fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    side: const BorderSide(color: Color(0xFF334155)),
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 32,
        letterSpacing: -0.5),
    headlineSmall: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 22,
        letterSpacing: -0.3),
    titleLarge: TextStyle(
        color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
    titleMedium: TextStyle(
        color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
    bodyLarge: TextStyle(color: Colors.white, fontSize: 15, height: 1.6),
    bodyMedium: TextStyle(color: kGreyDark, fontSize: 13),
    labelSmall:
        TextStyle(color: kGreyDark, fontSize: 11, fontWeight: FontWeight.w500),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPrimaryDark,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0,
      textStyle: const TextStyle(
          fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Inter'),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: kPrimaryDark,
      side: const BorderSide(color: kPrimaryDark),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
          fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Inter'),
    ),
  ),
  fontFamily: 'Inter',
);
