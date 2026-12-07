import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Pantalla que tapa el contenido mientras la app está bloqueada.
class LockScreen extends StatelessWidget {
  const LockScreen({super.key, required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(brandMarkAsset, height: 64, semanticLabel: appName),
                const SizedBox(height: 16),
                Text(appName, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Icon(Icons.lock_outline, color: scheme.primary),
                const SizedBox(height: 8),
                const Text(
                  'Tus datos de salud están protegidos.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onUnlock,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Desbloquear'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
