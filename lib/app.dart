import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/security.dart';
import 'core/theme.dart';
import 'data/app_data.dart';
import 'data/database.dart';
import 'features/consent_screen.dart';
import 'features/home_shell.dart';
import 'features/lock_screen.dart';

class DoctorIaApp extends StatelessWidget {
  const DoctorIaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AppGate(),
    );
  }
}

enum _Stage { loading, consent, locked, ready, error }

/// Controla el arranque: consentimiento → desbloqueo → abrir base de datos.
/// También vuelve a bloquear si la app pasa más de 1 minuto en segundo plano.
class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> with WidgetsBindingObserver {
  static const _relockAfter = Duration(minutes: 1);

  final _keys = SecureKeyStore();
  final _lock = AppLock();

  _Stage _stage = _Stage.loading;
  AppData? _data;
  bool _lockAvailable = false;
  bool _authInProgress = false;
  DateTime? _pausedAt;
  String _error = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _data?.db.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_authInProgress) return; // el diálogo de huella también pausa la app
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (_stage == _Stage.ready &&
          _lockAvailable &&
          pausedAt != null &&
          DateTime.now().difference(pausedAt) > _relockAfter) {
        _unlockAndOpen();
      }
    }
  }

  Future<void> _start() async {
    try {
      final consent = await _keys.consentDate();
      if (!mounted) return;
      if (consent == null) {
        setState(() => _stage = _Stage.consent);
        return;
      }
      await _unlockAndOpen();
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> _unlockAndOpen() async {
    if (_authInProgress || !mounted) return;
    try {
      setState(() => _stage = _Stage.locked);
      _lockAvailable = await _lock.isAvailable();
      if (_lockAvailable) {
        _authInProgress = true;
        final ok = await _lock.unlock();
        _authInProgress = false;
        _pausedAt = null;
        if (!ok) return; // se queda en la pantalla de bloqueo
      }
      if (_data == null) {
        final key = await _keys.getOrCreateDatabaseKey();
        final db = await AppDatabase.open(key);
        final data = AppData(db);
        await data.loadAll();
        _data = data;
      }
      if (mounted) setState(() => _stage = _Stage.ready);
    } catch (e) {
      _authInProgress = false;
      _fail(e);
    }
  }

  Future<void> _acceptConsent() async {
    await _keys.saveConsent(DateTime.now());
    await _unlockAndOpen();
  }

  /// Borra TODO: base de datos, clave y consentimiento.
  Future<void> _wipeAll() async {
    final data = _data;
    _data = null;
    await data?.db.close();
    await AppDatabase.deleteFiles();
    await _keys.wipe();
    if (mounted) setState(() => _stage = _Stage.consent);
  }

  void _fail(Object e) {
    if (!mounted) return;
    setState(() {
      _stage = _Stage.error;
      _error = e.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return switch (_stage) {
      _Stage.loading => const SplashView(),
      _Stage.consent => ConsentScreen(onAccepted: _acceptConsent),
      _Stage.locked => LockScreen(onUnlock: _unlockAndOpen),
      _Stage.ready => AppScope(
          data: _data!,
          child: HomeShell(lockAvailable: _lockAvailable, onWipeAll: _wipeAll),
        ),
      _Stage.error => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 12),
                  const Text('No se ha podido abrir la app.'),
                  const SizedBox(height: 8),
                  Text(_error, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _start, child: const Text('Reintentar')),
                ],
              ),
            ),
          ),
        ),
    };
  }
}

/// Pantalla de inicio mientras la app arranca.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(brandMarkAsset, width: 120, semanticLabel: appName),
                  const SizedBox(height: 22),
                  Text(
                    appName,
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text('Tu asistente personal de salud', style: TextStyle(color: muted)),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 120, child: LinearProgressIndicator()),
                    const SizedBox(height: 48),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock, size: 14, color: muted),
                        const SizedBox(width: 6),
                        Text(
                          'Tus datos, solo en tu móvil',
                          style: theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
