import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

const hijau = Color(0xFF1E4D40), bata = Color(0xFFC86D51), pasir = Color(0xFFF2C58A);
const jarak = 16.0, sudut = 20.0;

const kategori = <String, (IconData, Color)>{
  'Wisata': (Icons.landscape_rounded, Color(0xFF2E7D5B)),
  'Budaya': (Icons.theater_comedy_rounded, bata),
  'Festival': (Icons.celebration_rounded, Color(0xFF7A5AA6)),
  'Kuliner': (Icons.ramen_dining_rounded, Color(0xFFB7791F)),
};

(IconData, Color) gaya(String k) => kategori[k] ?? (Icons.event, hijau);

final gelap = ValueNotifier(false);

Future<void> muatTema() async =>
    gelap.value = (await SharedPreferences.getInstance()).getBool('gelap') ?? false;

Future<void> gantiTema() async {
  gelap.value = !gelap.value;
  (await SharedPreferences.getInstance()).setBool('gelap', gelap.value);
}

ThemeData buatTema(Brightness b) {
  final terang = b == Brightness.light;
  final skema = ColorScheme.fromSeed(seedColor: hijau, brightness: b).copyWith(
    primary: terang ? hijau : const Color(0xFF8FD1BC),
    surface: terang ? const Color(0xFFF6F7F4) : const Color(0xFF101916),
  );
  final t = ThemeData(colorScheme: skema, scaffoldBackgroundColor: skema.surface);
  return t.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(t.textTheme),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: terang ? Colors.white : const Color(0xFF1A2622),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: skema.primary, width: 2)),
    ),
  );
}
