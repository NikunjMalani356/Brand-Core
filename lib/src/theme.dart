import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Brand palette: clean light blue, shared by every game in the family.
abstract final class C {
  static const bg = Color(0xFFF6F8FC);
  static const surface = Color(0xFFFFFFFF);
  static const tile = Color(0xFFEDF2FA);
  static const line = Color(0xFFD9E2EE);
  static const ink = Color(0xFF2B3B55);
  static const muted = Color(0xFF8A97AB);
  static const faint = Color(0xFFB9C3D2);
  static const blue = Color(0xFF2F80ED);
  static const blueDark = Color(0xFF1E5FC4);
  static const blueSoft = Color(0xFFE3EEFD);
  static const gold = Color(0xFFF5B82E);
  static const green = Color(0xFF2FB874);
  static const greenSoft = Color(0xFFDDF5E8);
  static const red = Color(0xFFEF5B5B);
  static const redSoft = Color(0xFFFDE4E4);
  static const white = Color(0xFFFFFFFF);
}

/// Game-surface tokens: tile/card ink, selection and hint colours.
abstract final class K {
  static const cardInk = Color(0xFF18202B);
  static const cardMuted = Color(0xFF5B6573);
  static const cardLine = Color(0xFFD9DEE7);
  static const select = Color(0xFF2F6FDB);
  static const hint = Color(0xFFE07A1F);
  static const emptySlot = Color(0xFFB8C0CC);
  static const cardShadow = [
    BoxShadow(color: Color(0x1418202B), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0D18202B), blurRadius: 10, offset: Offset(0, 4)),
  ];
}

abstract final class T {
  /// Tests switch this off so no font download is attempted.
  static bool useGoogleFonts = true;

  static TextStyle _f(TextStyle s) => useGoogleFonts ? GoogleFonts.inter(textStyle: s) : s;

  static TextStyle title(double size, {Color color = C.ink, FontWeight weight = FontWeight.w800}) =>
      _f(TextStyle(fontSize: size, fontWeight: weight, color: color, height: 1.1, letterSpacing: -0.5));

  static TextStyle body(double size, {FontWeight weight = FontWeight.w500, Color color = C.ink, double? height}) =>
      _f(TextStyle(fontSize: size, fontWeight: weight, color: color, height: height));

  static TextStyle label(double size, {Color color = C.muted}) =>
      _f(TextStyle(fontSize: size, fontWeight: FontWeight.w600, color: color, letterSpacing: 1.2));

  static TextStyle number(double size, {Color color = C.ink}) =>
      _f(TextStyle(fontSize: size, fontWeight: FontWeight.w500, color: color, height: 1));

  /// Space Grotesk: card faces and the big slot numbers.
  static TextStyle display(
    double size, {
    Color color = K.cardInk,
    FontWeight weight = FontWeight.w600,
    bool italic = false,
  }) {
    final s = TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.05,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    );
    return useGoogleFonts ? GoogleFonts.spaceGrotesk(textStyle: s) : s;
  }
}

/// System bars for light screens.
const lightSystemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: C.surface,
  systemNavigationBarDividerColor: C.surface,
  systemNavigationBarIconBrightness: Brightness.dark,
  systemNavigationBarContrastEnforced: false,
);

/// Same, but with white status-bar icons for screens with a blue top.
final blueTopSystemBars = lightSystemBars.copyWith(
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: C.bg,
  colorScheme: ColorScheme.fromSeed(seedColor: C.blue, primary: C.blue, surface: C.bg),
  textTheme: T.useGoogleFonts ? GoogleFonts.interTextTheme() : null,
  splashFactory: InkRipple.splashFactory,
);
