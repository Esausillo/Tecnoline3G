import 'package:flutter/material.dart';

class C {
  static const fondo = Color(0xFF0B0712);
  static const tarjeta = Color(0xFF161229);
  static const borde = Color(0xFF2E2556);
  static const primario = Color(0xFF7C4DFF);
  static const tenue = Color(0xFF9A93B8);
  static const navSel = Color(0xFFB794FF);
  static const rojo = Color(0xFFFF8A80);
}

OutlineInputBorder _b(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c),
    );

ThemeData temaApp() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: C.fondo,
      colorScheme: const ColorScheme.dark(primary: C.primario, surface: C.tarjeta),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: C.fondo,
        hintStyle: const TextStyle(color: Color(0xFF6E6788)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: _b(C.borde),
        enabledBorder: _b(C.borde),
        focusedBorder: _b(C.primario),
      ),
    );