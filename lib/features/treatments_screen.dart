import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/models.dart';
import '../ui/common.dart';

class TreatmentsScreen extends StatelessWidget {
  const TreatmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final now = DateTime.now();
    final active = data.treatments.where((t) => t.isActiveOn(now)).toList();
    final inactive = data.treatments.where((t) => !t.isActiveOn(now)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tratamientos')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Añadir tratamiento',
        onPressed: () => openTreatmentForm(context),
        child: const Icon(Icons.add),
      ),
      body: data.treatments.isEmpty
          ? const EmptyState(
              icon: Icons.medication_outlined,
              message: 'Añade los tratamientos que te ha pautado tu médico '
                  'para tener tus tomas organizadas.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                if (active.isNotEmpty) const SectionTitle('Activos'),
                for (final t in active) _TreatmentTile(t),
                if (inactive.isNotEmpty) const SectionTitle('Finalizados o futuros'),
                for (final t in inactive) _TreatmentTile(t),
              ],
            ),
    );
  }
}

class _TreatmentTile extends StatelessWidget {
  const _TreatmentTile(this.t);

  final Treatment t;

  @override
  Widget build(BuildContext context) {
    final times = ([...t.times]..sort()).map((h) => h.format()).join(', ');
    final period = t.endDate == null
        ? 'Desde ${fmtDate(t.startDate)}'
        : '${fmtDate(t.startDate)} – ${fmtDate(t.endDate!)}';
    return ListTile(
      leading: const Icon(Icons.medication_outlined),
      title: Text('${t.medication} · ${t.dose}'),
      subtitle: Text('$times\n$period'),
      isThreeLine: true,
      onTap: () => openTreatmentForm(context, existing: t),
    );
  }
}

Future<void> openTreatmentForm(BuildContext context, {Treatment? existing}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => TreatmentFormScreen(existing: existing)),
  );
}

class TreatmentFormScreen extends StatefulWidget {
  const TreatmentFormScreen({super.key, this.existing});

  final Treatment? existing;

  @override
  State<TreatmentFormScreen> createState() => _TreatmentFormScreenState();
}

class _TreatmentFormScreenState extends State<TreatmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _medication;
  late final TextEditingController _dose;
  late final TextEditingController _notes;
  late List<HourMinute> _times;
  late DateTime _start;
  DateTime? _end;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _medication = TextEditingController(text: e?.medication ?? '');
    _dose = TextEditingController(text: e?.dose ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _times = [...?e?.times];
    if (_times.isEmpty) _times = [const HourMinute(8, 0)];
    _start = e?.startDate ?? dateOnly(DateTime.now());
    _end = e?.endDate;
  }

  @override
  void dispose() {
    _medication.dispose();
    _dose.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _addTime() async {
    final picked = await pickTime(context, const TimeOfDay(hour: 8, minute: 0));
    if (picked == null || !mounted) return;
    final hm = HourMinute(picked.hour, picked.minute);
    if (_times.contains(hm)) return;
    setState(() => _times = [..._times, hm]..sort());
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Añade al menos una hora de toma.')),
      );
      return;
    }
    if (_end != null && _end!.isBefore(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La fecha de fin es anterior a la de inicio.')),
      );
      return;
    }
    setState(() => _saving = true);
    final t = Treatment(
      id: widget.existing?.id,
      medication: _medication.text.trim(),
      dose: _dose.text.trim(),
      times: _times,
      startDate: _start,
      endDate: _end,
      notes: _notes.text.trim(),
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    await AppScope.read(context).saveTreatment(t);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final id = widget.existing?.id;
    if (id == null) return;
    final ok = await confirmDialog(
      context,
      title: 'Borrar tratamiento',
      message: 'Se borrará el tratamiento y el registro de sus tomas.',
    );
    if (!ok || !mounted) return;
    await AppScope.read(context).deleteTreatment(id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Editar tratamiento' : 'Nuevo tratamiento'),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Borrar',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const MedicalDisclaimer(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _medication,
              decoration: const InputDecoration(
                labelText: 'Medicamento',
                hintText: 'Ej.: Omeprazol 20 mg',
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dose,
              decoration: const InputDecoration(
                labelText: 'Dosis por toma (como pone el documento)',
                hintText: 'Ej.: 1 comprimido',
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 16),
            Text('Horas de las tomas', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in _times)
                  InputChip(
                    label: Text(t.format()),
                    onDeleted: () => setState(() => _times = [..._times]..remove(t)),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: const Text('Añadir hora'),
                  onPressed: _addTime,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.play_arrow_outlined),
              title: const Text('Empieza'),
              subtitle: Text(fmtDate(_start)),
              onTap: () async {
                final d = await pickDate(context, _start);
                if (d != null && mounted) setState(() => _start = dateOnly(d));
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.stop_outlined),
              title: const Text('Termina'),
              subtitle: Text(_end == null ? 'Sin fecha de fin' : fmtDate(_end!)),
              trailing: _end == null
                  ? null
                  : IconButton(
                      tooltip: 'Quitar fecha de fin',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _end = null),
                    ),
              onTap: () async {
                final d = await pickDate(context, _end ?? _start);
                if (d != null && mounted) setState(() => _end = dateOnly(d));
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
