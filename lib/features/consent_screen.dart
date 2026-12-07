import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Primera pantalla: consentimiento explícito (art. 9.2.a RGPD).
/// Textos en borrador: pendientes de revisión por el abogado.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key, required this.onAccepted});

  final Future<void> Function() onAccepted;

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _health = false;
  bool _notMedical = false;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canContinue = _health && _notMedical && !_busy;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(brandMarkAsset, height: 56, semanticLabel: appName),
            ),
            const SizedBox(height: 16),
            Text('Bienvenido a $appName', style: text.headlineSmall),
            const SizedBox(height: 12),
            const Text(
              '$appName es tu asistente personal de salud: guarda tus citas, '
              'tratamientos e informes y te recuerda las tomas que te ha '
              'indicado tu médico.',
            ),
            const SizedBox(height: 16),
            const _Point(
              icon: Icons.phone_android,
              text: 'Tus datos se guardan solo en este móvil, cifrados. '
                  'No tenemos servidores con tu información: no podemos verla.',
            ),
            const _Point(
              icon: Icons.no_photography_outlined,
              text: 'Cuando fotografías un documento, la imagen no se guarda. '
                  'Solo se guardan los datos que tú confirmes.',
            ),
            const _Point(
              icon: Icons.delete_outline,
              text: 'Puedes borrar todos tus datos en cualquier momento desde Ajustes.',
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              value: _health,
              onChanged: (v) => setState(() => _health = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Acepto que la app trate los datos de salud que yo introduzca '
                '(citas, tratamientos e informes) con la única finalidad de '
                'organizarlos y enviarme recordatorios en este dispositivo.',
              ),
            ),
            CheckboxListTile(
              value: _notMedical,
              onChanged: (v) => setState(() => _notMedical = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Entiendo que la app no diagnostica, no recomienda tratamientos '
                'y no sustituye a mi médico ni a mi farmacéutico.',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: canContinue
                  ? () async {
                      setState(() => _busy = true);
                      await widget.onAccepted();
                      if (mounted) setState(() => _busy = false);
                    }
                  : null,
              child: const Text('Empezar'),
            ),
            const SizedBox(height: 8),
            Text(
              'En caso de urgencia, llama al 112.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
