# Doctor IA — app

Asistente personal de salud para Android e iPhone, hecha con Flutter.
Guarda citas, tratamientos e historial **cifrados y solo en el móvil**. No hay servidor.

> Estado: versión 0.1 (esqueleto). Funciona el alta manual de tratamientos, citas e
> historial, las tomas del día, el bloqueo con huella o Face ID y el borrado total.
> Siguiente bloque: lectura de documentos con la cámara (OCR en el móvil) y avisos locales.

## Cómo ejecutarla en tu ordenador

### 1. Instala Flutter
Sigue la guía oficial: https://docs.flutter.dev/get-started/install
Comprueba que todo está bien con:

```bash
flutter doctor
```

### 2. Genera las carpetas de Android e iOS (solo la primera vez)
Desde la carpeta del repo:

```bash
flutter create . --org es.doctoria --project-name doctor_ia --platforms android,ios
rm test/widget_test.dart   # test de ejemplo que crea Flutter y no aplica
```

`flutter create` no toca el código de `lib/`, solo añade `android/` e `ios/`.

### 3. Ajustes de Android (obligatorios)

1. **Huella / PIN:** en `android/app/src/main/kotlin/.../MainActivity.kt` cambia
   `FlutterActivity` por `FlutterFragmentActivity`:

   ```kotlin
   import io.flutter.embedding.android.FlutterFragmentActivity

   class MainActivity : FlutterFragmentActivity()
   ```

2. **Versión mínima de Android:** en `android/app/build.gradle.kts` (o `build.gradle`),
   dentro de `defaultConfig`, pon `minSdk = 24`.

3. **Sin copias automáticas a Google Drive** (para que la base de datos no salga del móvil):
   en `android/app/src/main/AndroidManifest.xml`, en la etiqueta `<application ...>` añade:

   ```xml
   android:allowBackup="false"
   android:fullBackupContent="false"
   ```

4. **Permiso de biometría:** en el mismo `AndroidManifest.xml`, antes de `<application>`:

   ```xml
   <uses-permission android:name="android.permission.USE_BIOMETRIC"/>
   ```

> La app **no pide permiso de Internet** en la versión final de Android. Es intencionado:
> así se garantiza que ningún dato sale del móvil.

### 4. Ajustes de iOS (obligatorios)
En `ios/Runner/Info.plist`, dentro de `<dict>`:

```xml
<key>NSFaceIDUsageDescription</key>
<string>Usamos Face ID para proteger tus datos de salud.</string>
```

### 5. Ejecuta

```bash
flutter pub get
flutter test        # tests de la lógica de datos
flutter run         # con un móvil conectado o un emulador abierto
```

## Marca

- **Colores:** en `lib/core/theme.dart` → `BrandColors.primary`. Pon ahí el color principal
  del logo; el resto de la paleta se genera a partir de él con buen contraste.
- **Tipografía:** la app usa **Atkinson Hyperlegible Next** (Google Fonts, gratis),
  diseñada para leerse muy bien: distingue 1/l/I y 0/O, algo importante en dosis y horas.
  Lato puede seguir en la web. Para activarla:
  1. Descarga la familia desde https://fonts.google.com/specimen/Atkinson+Hyperlegible+Next
  2. Copia `AtkinsonHyperlegibleNext-Regular.ttf`, `-Medium.ttf` y `-Bold.ttf` en `assets/fonts/`.
  3. Descomenta el bloque `fonts:` de `pubspec.yaml`.
  4. En `lib/core/theme.dart` pon `AppFonts.body = 'AtkinsonHyperlegibleNext'`.

## Estructura

```
lib/
  main.dart               arranque
  app.dart                consentimiento → bloqueo → abrir base de datos
  core/
    security.dart         clave en Keychain/Keystore y bloqueo biométrico
    theme.dart            nombre, colores y tipografía
  data/
    models.dart           modelos (Dart puro, con tests)
    database.dart         SQLite cifrado con SQLCipher
    app_data.dart         estado en memoria para las pantallas
  features/               pantallas (Hoy, Tratamientos, Citas, Historial, Ajustes…)
  ui/common.dart          formatos de fecha y widgets comunes
docs/ARQUITECTURA.md      decisiones de privacidad y diseño
```
