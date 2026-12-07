import 'package:flutter/material.dart';

import '../ui/common.dart';
import 'appointments_screen.dart';
import 'history_screen.dart';
import 'treatments_screen.dart';

/// Punto de entrada para añadir un documento.
/// Siguiente bloque: cámara + lectura (OCR) en el dispositivo con ML Kit,
/// y pantalla de "revisa y confirma". Por ahora, alta manual.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Añadir documento')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalDisclaimer(
            text: 'Muy pronto podrás fotografiar el documento y la app lo '
                'transcribirá en el propio móvil, sin guardar la imagen. '
                'De momento, elige qué quieres añadir y escríbelo.',
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.medication_outlined),
            title: const Text('Un tratamiento'),
            subtitle: const Text('Receta u hoja de tratamiento'),
            onTap: () => nav.pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const TreatmentFormScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: const Text('Una cita'),
            subtitle: const Text('Justificante o citación'),
            onTap: () => nav.pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const AppointmentFormScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Un informe o analítica'),
            subtitle: const Text('Se guarda en tu historial'),
            onTap: () => nav.pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const HistoryFormScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
