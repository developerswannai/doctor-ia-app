# Reglas del repo (Doctor IA app)

- Los datos de salud **nunca** salen del dispositivo: no añadir backend, analítica, SDKs de
  terceros con red, ni informes de errores con contenido. Si una función lo necesita, parar y
  consultarlo antes.
- La app **no es producto sanitario**: no diagnosticar, no interpretar resultados, no sugerir
  ni modificar dosis o tratamientos, no avisar de interacciones. Solo transcribir, organizar
  y recordar lo que pautó el médico.
- Todo dato extraído de un documento pasa por una pantalla de confirmación del usuario.
- Interfaz en español de España. Textos claros, pensados también para personas mayores.
- `lib/data/models.dart` es Dart puro y lleva tests en `test/`.
- Ver `docs/ARQUITECTURA.md` para el detalle.
