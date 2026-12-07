import 'package:flutter/material.dart';

/// Nombre visible de la app. Cambiar aquí si se decide otro nombre.
const appName = 'Doctor IA';

/// Colores de marca.
/// TODO(branding): sustituir por los colores exactos del logo de doctoria.es.
class BrandColors {
  static const primary = Color(0xFF06B6D4);
}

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
