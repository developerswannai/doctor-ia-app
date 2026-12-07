import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/models.dart';
import '../ui/common.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Historial')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Añadir al historial',
        onPressed: () => openHistoryForm(context),
        child: const Icon(Icons.add),
      ),
      body: data.history.isEmpty
          ? const EmptyState(
              icon: Icons.folder_outlined,
              message: 'Aquí se guardan tus informes, analíticas y recetas, '
                  'ordenados por fecha.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: data.history.length,
              itemBuilder: (context, i) {
                final e = data.history[i];
                return ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(e.title),
                  subtitle: Text('${e.kind.label} · ${fmtDate(e.date)}'),
                  onTap: () => openHistoryForm(context, existing: e),
                );
              },
            ),
    );
  }
}

Future<void> openHistoryForm(BuildContext context, {HistoryEntry? existing}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => HistoryFormScreen(existing: existing)),
  );
}

class HistoryFormScreen extends StatefulWidget {
  const HistoryFormScreen({super.key, this.existing});

  final HistoryEntry? existing;

  @override
  State<HistoryFormScreen> createState() => _HistoryFormScreenState();
}

class _HistoryFormScreenState extends State<HistoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _content;
  late DateTime _date;
  late HistoryKind _kind;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _content = TextEditingController(text: e?.content ?? '');
    _date = e?.date ?? dateOnly(DateTime.now());
    _kind = e?.kind ?? HistoryKind.informe;
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final entry = HistoryEntry(
      id: widget.existing?.id,
      date: _date,
      kind: _kind,
      title: _title.text.trim(),
      content: _content.text.trim(),
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    await AppScope.read(context).saveHistoryEntry(entry);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final id = widget.existing?.id;
    if (id == null) return;
    final ok = await confirmDialog(
      context,
      title: 'Borrar del historial',
      message: 'Se borrará esta entrada del historial.',
    );
    if (!ok || !mounted) return;
    await AppScope.read(context).deleteHistoryEntry(id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Editar entrada' : 'Nueva entrada'),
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
            Text('Tipo', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in HistoryKind.values)
                  ChoiceChip(
                    label: Text(k.label),
                    selected: _kind == k,
                    onSelected: (_) => setState(() => _kind = k),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Título',
                hintText: 'Ej.: Informe de alta, Analítica de sangre',
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Fecha del documento'),
              subtitle: Text(fmtDate(_date)),
              onTap: () async {
                final d = await pickDate(context, _date);
                if (d != null && mounted) setState(() => _date = dateOnly(d));
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _content,
              decoration: const InputDecoration(
                labelText: 'Contenido',
                hintText: 'Lo que pone el documento',
                alignLabelWithHint: true,
              ),
              maxLines: 10,
              minLines: 5,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _saving ? null : _save, child: const Text('Guardar')),
          ],
        ),
      ),
    );
  }
}
