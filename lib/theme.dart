import 'package:flutter/material.dart';

/// Cores da marca Dona (Rosa Dona, Rosa forte, Rosa claro e Preto).
class HH {
  static const prim = Color(0xFFF0457A); // Rosa Dona
  static const primEscura = Color(0xFFC8195A); // Rosa forte
  static const primClara = Color(0xFFFFF0F4); // fundo rosado suave
  static const rosaClaro = Color(0xFFFFB8CC); // Rosa claro
  static const primTexto = Color(0xFFC8195A);
  static const azul = Color(0xFF2F7BF5); // selo de verificada
  static const destaque = Color(0xFFFFB020);
  static const venda = Color(0xFF0E9F6E);
  static const vendaClara = Color(0xFFE3F6EE);
  static const erro = Color(0xFFD92D45);
  static const texto = Color(0xFF141414);
  static const suave = Color(0xFF6E6469);
  static const borda = Color(0xFFEFE6E9);
  static const fundo = Color(0xFFFAF7F8);
  static const sup = Color(0xFFFFFFFF);
  static const lilas = Color(0xFFF3E8FA);

  // Espaços (grade de 4/8 px) e raios
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0;
  static const raio = 16.0;
}

ThemeData herhubTheme({bool altoContraste = false}) {
  final texto = altoContraste ? Colors.black : HH.texto;
  final suave = altoContraste ? const Color(0xFF2B2B2B) : HH.suave;
  final prim = altoContraste ? HH.primEscura : HH.prim;
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Helvetica',
    colorScheme: ColorScheme.fromSeed(
      seedColor: prim,
      primary: prim,
      surface: HH.sup,
      error: HH.erro,
    ),
    scaffoldBackgroundColor: HH.sup,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: texto, displayColor: texto)
        .copyWith(
          headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: texto, letterSpacing: -0.4, height: 1.2),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: texto, height: 1.25),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: texto, height: 1.35),
          bodyLarge: TextStyle(fontSize: 16, color: texto, height: 1.45),
          bodyMedium: TextStyle(fontSize: 14, color: suave, height: 1.45),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: texto),
          bodySmall: TextStyle(fontSize: 12, color: suave, height: 1.4),
        ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: HH.fundo,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HH.borda)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HH.borda)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: prim, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HH.erro, width: 2)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HH.erro, width: 2)),
      hintStyle: const TextStyle(color: HH.suave),
      errorStyle: const TextStyle(color: HH.erro, fontWeight: FontWeight.w500),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: HH.texto),
  );
}
