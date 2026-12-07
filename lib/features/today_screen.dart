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

    final weekAhead = now.add(const Duration(days: 7));
    final upcoming = data.appointments
        .where((a) => a.dateTime.isAfter(now) && a.dateTime.isBefore(weekAhead))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(capitalize(fmtDayLong(now)))),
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
