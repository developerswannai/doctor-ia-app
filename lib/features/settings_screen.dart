import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../ui/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.lockAvailable, required this.onWipeAll});

  final bool lockAvailable;
  final Future<void> Function() onWipeAll;

  Future<void> _confirmWipe(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Borrar todos mis datos',
      message: 'Se borrarán de este móvil todos tus tratamientos, citas e '
          'historial. No se puede deshacer: no existe ninguna copia en '
          'nuestros servidores.',
      confirmLabel: 'Borrar todo',
    );
    if (ok) await onWipeAll();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          const SectionTitle('Privacidad'),
          const ListTile(
            leading: Icon(Icons.phone_android),
            title: Text('Tus datos están solo en este móvil'),
            subtitle: Text(
              'Cifrados y sin copia en ningún servidor. Ni siquiera nosotros podemos verlos.',
            ),
          ),
          ListTile(
            leading: Icon(lockAvailable ? Icons.lock_outline : Icons.lock_open),
            title: const Text('Bloqueo de la app'),
            subtitle: Text(
              lockAvailable
                  ? 'Activo: se pide huella, Face ID o PIN al abrir la app.'
                  : 'Tu móvil no tiene bloqueo de pantalla. Te recomendamos '
                      'activar un PIN o huella en los ajustes del teléfono.',
            ),
          ),
          const ListTile(
            leading: Icon(Icons.backup_outlined),
            title: Text('Copia de seguridad'),
            subtitle: Text('Próximamente: exportar una copia cifrada a tu propia nube.'),
            enabled: false,
          ),
          const SectionTitle('Información'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Acerca de'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: appName,
              applicationVersion: '0.1.0',
              children: const [
                Text(
                  'Agenda personal de salud. No diagnostica, no recomienda '
                  'tratamientos y no sustituye a tu médico. En caso de urgencia, '
                  'llama al 112.',
                ),
              ],
            ),
          ),
          const SectionTitle('Zona peligrosa'),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined, color: scheme.error),
            title: Text('Borrar todos mis datos', style: TextStyle(color: scheme.error)),
            onTap: () => _confirmWipe(context),
          ),
        ],
      ),
    );
  }
}
