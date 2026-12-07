# Arquitectura y privacidad

## Principio: los datos de salud nunca salen del móvil

| Qué | Dónde vive | Quién puede leerlo |
|---|---|---|
| Tratamientos, citas, historial, tomas | SQLite cifrado (SQLCipher, AES-256) en el móvil | Solo el usuario, con la app desbloqueada |
| Clave de cifrado (256 bits aleatorios) | Keychain (iOS, `this_device`) / Keystore (Android) | Solo la app, en ese dispositivo |
| Fotos de documentos (próximo bloque) | Solo en memoria durante la lectura | Nadie: se descartan al terminar |
| Consentimiento | Almacén seguro del móvil | Solo la app |

No hay backend, ni analítica, ni informes de errores con contenido, ni llamadas de red.
En Android, la versión final no declara el permiso `INTERNET`.

## Decisiones

- **Finalidad acotada (no producto sanitario):** la app transcribe, organiza y recuerda lo que
  ya ha pautado el médico. No interpreta resultados, no sugiere dosis ni tratamientos y no
  avisa de interacciones. Cualquier función nueva debe respetar esto (ver el documento de
  validación legal).
- **El usuario confirma todo:** nada se guarda sin pasar por un formulario que el usuario
  revisa, con el aviso de comprobar dosis y horarios.
- **Bloqueo:** huella, Face ID o PIN del sistema al abrir y tras 1 minuto en segundo plano.
- **Borrado total:** Ajustes → "Borrar todos mis datos" elimina la base de datos, la clave
  y el consentimiento.
- **Sin copias automáticas del sistema:** `allowBackup=false` en Android; la clave de iOS es
  `this_device` y no viaja en copias de iCloud.
- **Estado simple:** `ChangeNotifier` + `InheritedNotifier`, sin dependencias extra.

## Próximos bloques

1. **Lectura de documentos en el móvil:** cámara propia (sin galería), OCR con ML Kit
   Text Recognition en el dispositivo, extracción de medicamento/dosis/horas/fechas con reglas
   y el nomenclátor de la AEMPS, pantalla de "revisa y confirma".
2. **Avisos locales** de tomas y citas (notificaciones programadas en el propio móvil, sin
   servidor), con textos que no revelen el medicamento en la pantalla bloqueada.
3. **Copia de seguridad cifrada** exportable a la nube personal del usuario.
4. **Ocultar el contenido** en el selector de apps (`FLAG_SECURE` en Android, vista de
   privacidad en iOS).
5. Suscripción con App Store / Google Play.
