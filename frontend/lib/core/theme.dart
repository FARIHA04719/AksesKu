import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet AksesKu: hijau hutan + sage + amber + kuning (terang dan gelap).
class Pal {
  final Color bg, surface, surfaceAlt, border, borderStrong, text, text2;
  final Color primary, primaryPressed, onPrimary, primaryTint, sage;
  final Color accent, onAccent, focus, star;
  final Color ok, okBg, warn, warnBg, err, errBg, pend, pendBg;

  const Pal({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.text2,
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.primaryTint,
    required this.sage,
    required this.accent,
    required this.onAccent,
    required this.focus,
    required this.star,
    required this.ok,
    required this.okBg,
    required this.warn,
    required this.warnBg,
    required this.err,
    required this.errBg,
    required this.pend,
    required this.pendBg,
  });

  /// TERANG. Sumber warna: #0C3B2E (hutan tua), #6D9773 (sage), #B46617 (kayu/amber), #FFBA00 (kuning).
  /// Catatan aksesibilitas: teks putih di atas sage hanya 3,3:1, jadi tombol utama memakai #0C3B2E (12,5:1)
  /// dan sage dipakai untuk ornamen, garis, dan latar ilustrasi saja.
  static const light = Pal(
    bg: Color(0xFFF4F8F4),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE1EEE4),
    border: Color(0xFFC9DCCE),
    borderStrong: Color(0xFF5F8268),
    text: Color(0xFF0C3B2E),
    text2: Color(0xFF3E5E50),
    primary: Color(0xFF0C3B2E),
    primaryPressed: Color(0xFF082A21),
    onPrimary: Color(0xFFFFFFFF),
    primaryTint: Color(0xFFD6EADB),
    sage: Color(0xFF6D9773),
    accent: Color(0xFFFFBA00),
    onAccent: Color(0xFF0C3B2E),
    focus: Color(0xFF1F4FD1),
    star: Color(0xFFB46617),
    ok: Color(0xFF1E7A4C),
    okBg: Color(0xFFE3F4EA),
    warn: Color(0xFF8A4B0B),
    warnBg: Color(0xFFFFF0D0),
    err: Color(0xFFB3261E),
    errBg: Color(0xFFFDEAE8),
    pend: Color(0xFF2F5C94),
    pendBg: Color(0xFFE4EDF8),
  );

  /// GELAP. Latar diturunkan dari #0C3B2E; tombol dan aksen utama memakai kuning #FFBA00 (sesuai wireframe).
  static const dark = Pal(
    bg: Color(0xFF07211A),
    surface: Color(0xFF0F3A2E),
    surfaceAlt: Color(0xFF17493B),
    border: Color(0xFF2D5A4B),
    borderStrong: Color(0xFF6D9773),
    text: Color(0xFFE9F5EC),
    text2: Color(0xFFB7D1BF),
    primary: Color(0xFFFFBA00),
    primaryPressed: Color(0xFFFFD166),
    onPrimary: Color(0xFF0C3B2E),
    primaryTint: Color(0xFF1B4A3A),
    sage: Color(0xFF6D9773),
    accent: Color(0xFFFFBA00),
    onAccent: Color(0xFF0C3B2E),
    focus: Color(0xFF8FB0FF),
    star: Color(0xFFFFBA00),
    ok: Color(0xFF7FD6A6),
    okBg: Color(0xFF1B3A2D),
    warn: Color(0xFFF0B35A),
    warnBg: Color(0xFF3A2B0E),
    err: Color(0xFFFF9C94),
    errBg: Color(0xFF41201E),
    pend: Color(0xFF9DC0F0),
    pendBg: Color(0xFF1B2E47),
  );
}

/// Skala spacing (kelipatan 4).
class Sp {
  static const s1 = 4.0, s2 = 8.0, s3 = 12.0, s4 = 16.0, s5 = 24.0, s6 = 32.0;
}

extension Ctx on BuildContext {
  Pal get c =>
      Theme.of(this).brightness == Brightness.dark ? Pal.dark : Pal.light;
  TextTheme get tt => Theme.of(this).textTheme;
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  final base = ThemeData(brightness: b, useMaterial3: true).textTheme;
  // Atkinson Hyperlegible dirancang untuk keterbacaan low-vision.
  // Urutan: versi Next -> versi klasik -> font bawaan (jika offline/tidak tersedia).
  TextTheme t = base;
  for (final family in const ['Atkinson Hyperlegible Next', 'Atkinson Hyperlegible']) {
    try {
      t = GoogleFonts.getTextTheme(family, base);
      break;
    } catch (_) {
      t = base;
    }
  }
  TextStyle s(TextStyle? x, double size, double line, FontWeight w) =>
      (x ?? const TextStyle())
          .copyWith(fontSize: size, height: line / size, fontWeight: w, color: p.text);
  t = t.copyWith(
    displaySmall: s(t.displaySmall, 28, 36, FontWeight.w700),
    headlineMedium: s(t.headlineMedium, 24, 32, FontWeight.w700),
    titleLarge: s(t.titleLarge, 20, 28, FontWeight.w600),
    titleMedium: s(t.titleMedium, 18, 26, FontWeight.w600),
    bodyLarge: s(t.bodyLarge, 16, 24, FontWeight.w400),
    bodyMedium: s(t.bodyMedium, 14, 20, FontWeight.w400),
    labelLarge: s(t.labelLarge, 16, 24, FontWeight.w600),
    labelMedium: s(t.labelMedium, 14, 20, FontWeight.w600),
    bodySmall: s(t.bodySmall, 13, 18, FontWeight.w500),
  );

  final cs = ColorScheme.fromSeed(seedColor: p.primary, brightness: b).copyWith(
    primary: p.primary,
    onPrimary: p.onPrimary,
    surface: p.surface,
    onSurface: p.text,
    error: p.err,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: cs,
    scaffoldBackgroundColor: p.bg,
    textTheme: t,
    primaryTextTheme: t,
    dividerColor: p.border,
    appBarTheme: AppBarTheme(
      backgroundColor: p.surface,
      foregroundColor: p.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: t.titleLarge,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: b == Brightness.dark ? const Color(0xFF2A6B55) : const Color(0xFF0C3B2E),
      contentTextStyle: t.bodyLarge?.copyWith(color: Colors.white),
      actionTextColor: p.accent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
