import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/models.dart';
import '../ui/common.dart';
import 'scan_screen.dart';

/// Resumen del día: tomas de hoy y próximas citas.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final now = DateTime.now();

    final doses = <(Treatment, DateTime)>[
      for (final t in data.treatments)
        if (t.id != null)
          for (final at in t.dosesOn(now)) (t, at),
    ]..sort((a, b) => a.$2.compareTo(b.$2));

    (Treatment, DateTime)? next;
    for (final d in doses) {
      if (d.$2.isAfter(now) && !data.takenToday.contains(doseKey(d.$1.id!, d.$2))) {
        next = d;
        break;
      }
    }

    final weekAhead = now.add(const Duration(days: 7));
    final upcoming = data.appointments
        .where((a) => a.dateTime.isAfter(now) && a.dateTime.isBefore(weekAhead))
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ScanScreen()),
        ),
        icon: const Icon(Icons.document_scanner_outlined),
        label: const Text('Añadir documento'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              capitalize(fmtDayLong(now)),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _NextDoseCard(next: next),
          ),
          const SectionTitle('Tomas de hoy'),
          if (doses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('No tienes tomas programadas para hoy.'),
            )
          else
            for (final (t, at) in doses)
              CheckboxListTile(
                value: data.takenToday.contains(doseKey(t.id!, at)),
                onChanged: (v) => data.setDoseTaken(t.id!, at, v ?? false),
                title: Text('${t.medication} · ${t.dose}'),
                subtitle: Text(fmtTime(at)),
                secondary: const Icon(Icons.medication_outlined),
              ),
          const SectionTitle('Próximas citas (7 días)'),
          if (upcoming.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('No tienes citas esta semana.'),
            )
          else
            for (final a in upcoming)
              ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(a.title),
                subtitle: Text([
                  capitalize(fmtDateTime(a.dateTime)),
                  if (a.place.isNotEmpty) a.place,
                ].join(' · ')),
              ),
        ],
      ),
    );
  }
}

/// Tarjeta destacada con la próxima toma pendiente de hoy.
class _NextDoseCard extends StatelessWidget {
  const _NextDoseCard({required this.next});

  final (Treatment, DateTime)? next;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final n = next;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
            child: Icon(
              n == null ? Icons.check : Icons.medication_outlined,
              color: scheme.onPrimary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n == null ? 'Sin tomas pendientes' : 'Próxima toma · ${fmtTime(n.$2)}',
                  style: text.labelLarge?.copyWith(color: scheme.onPrimaryContainer),
                ),
                const SizedBox(height: 4),
                Text(
                  n == null ? 'No te quedan tomas por hoy.' : '${n.$1.medication} · ${n.$1.dose}',
                  style: text.titleMedium?.copyWith(color: scheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
