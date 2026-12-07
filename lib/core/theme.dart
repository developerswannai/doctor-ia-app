import 'package:flutter/material.dart';

/// Nombre visible de la app. Cambiar aquí si se decide otro nombre.
const appName = 'Doctor IA';

/// Colores de marca, tomados del logo de doctoria.es.
/// La paleta de la app se genera a partir del azul con contraste accesible
/// (por eso los botones salen en un azul algo más oscuro que el del logo).
class BrandColors {
  static const blue = Color(0xFF3599D7);
  static const green = Color(0xFF006224);
  static const lime = Color(0xFF96BA10);
  static const primary = blue;
}

/// Símbolo del logo (el check), sin texto.
const brandMarkAsset = 'assets/brand/mark.png';

/// Tipografía.
/// Se usa Atkinson Hyperlegible Next en la app (diseñada para máxima
/// legibilidad: distingue bien 1/l/I y 0/O, clave para dosis y horas).
/// Lato puede seguir en la web de marketing.
/// Mientras no se añadan los archivos de fuente, se usa la del sistema.
class AppFonts {
  static const String? body = null; // 'AtkinsonHyperlegibleNext'
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: BrandColors.primary,
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppFonts.body,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
    ),
  );
}
