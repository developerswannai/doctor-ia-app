import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/models.dart';
import '../ui/common.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final now = DateTime.now();
    final upcoming = data.appointments.where((a) => !a.dateTime.isBefore(now)).toList();
    final past = data.appointments.where((a) => a.dateTime.isBefore(now)).toList().reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Citas')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Añadir cita',
        onPressed: () => openAppointmentForm(context),
        child: const Icon(Icons.add),
      ),
      body: data.appointments.isEmpty
          ? const EmptyState(
              icon: Icons.event_outlined,
              message: 'Añade tus citas médicas para tenerlas a mano.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                if (upcoming.isNotEmpty) const SectionTitle('Próximas'),
                for (final a in upcoming) _AppointmentTile(a),
                if (past.isNotEmpty) const SectionTitle('Pasadas'),
                for (final a in past) _AppointmentTile(a),
              ],
            ),
    );
  }
}

class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile(this.a);

  final Appointment a;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.event_outlined),
      title: Text(a.title),
      subtitle: Text([
        capitalize(fmtDateTime(a.dateTime)),
        if (a.place.isNotEmpty) a.place,
      ].join(' · ')),
      onTap: () => openAppointmentForm(context, existing: a),
    );
  }
}

Future<void> openAppointmentForm(BuildContext context, {Appointment? existing}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => AppointmentFormScreen(existing: existing)),
  );
}

class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({super.key, this.existing});

  final Appointment? existing;

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _place;
  late final TextEditingController _notes;
  late DateTime _when;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _place = TextEditingController(text: e?.place ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    final tomorrow = dateOnly(DateTime.now()).add(const Duration(days: 1));
    _when = e?.dateTime ?? DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9);
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await pickDate(context, _when);
    if (d == null || !mounted) return;
    setState(() => _when = DateTime(d.year, d.month, d.day, _when.hour, _when.minute));
  }

  Future<void> _pickTime() async {
    final t = await pickTime(context, TimeOfDay.fromDateTime(_when));
    if (t == null || !mounted) return;
    setState(() => _when = DateTime(_when.year, _when.month, _when.day, t.hour, t.minute));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final a = Appointment(
      id: widget.existing?.id,
      title: _title.text.trim(),
      dateTime: _when,
      place: _place.text.trim(),
      notes: _notes.text.trim(),
    );
    await AppScope.read(context).saveAppointment(a);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final id = widget.existing?.id;
    if (id == null) return;
    final ok = await confirmDialog(context, title: 'Borrar cita', message: 'Se borrará esta cita.');
    if (!ok || !mounted) return;
    await AppScope.read(context).deleteAppointment(id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Editar cita' : 'Nueva cita'),
        actions: [
          if (editing)
            IconButton(tooltip: 'Borrar', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Especialidad o motivo',
                hintText: 'Ej.: Cardiología',
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Día'),
              subtitle: Text(capitalize(fmtDayLong(_when))),
              onTap: _pickDate,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: const Text('Hora'),
              subtitle: Text(fmtTime(_when)),
              onTap: _pickTime,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _place,
              decoration: const InputDecoration(
                labelText: 'Lugar (opcional)',
                hintText: 'Ej.: Centro de Salud, consulta 12',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _saving ? null : _save, child: const Text('Guardar')),
          ],
        ),
      ),
    );
  }
}
