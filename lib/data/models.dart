// Modelos de datos. Dart puro (sin Flutter) para poder probarlos con tests.

/// Fecha sin hora (medianoche local).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Fecha en formato AAAA-MM-DD.
String isoDate(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

/// Lee una fecha AAAA-MM-DD como medianoche local.
DateTime parseIsoDate(String s) {
  final parts = s.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}

/// Hora del día (HH:MM), independiente de Flutter.
class HourMinute implements Comparable<HourMinute> {
  const HourMinute(this.hour, this.minute)
      : assert(hour >= 0 && hour < 24),
        assert(minute >= 0 && minute < 60);

  final int hour;
  final int minute;

  /// Acepta "8:00", "08:00", "8.00" y "8h00". Devuelve null si no es válida.
  static HourMinute? tryParse(String input) {
    final match = RegExp(r'^(\d{1,2})[:.h](\d{2})$').firstMatch(input.trim());
    if (match == null) return null;
    final h = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    if (h > 23 || m > 59) return null;
    return HourMinute(h, m);
  }

  int get totalMinutes => hour * 60 + minute;

  String format() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(HourMinute other) => totalMinutes.compareTo(other.totalMinutes);

  @override
  bool operator ==(Object other) =>
      other is HourMinute && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => format();
}

/// Tratamiento pautado por el médico, tal y como lo confirma el usuario.
/// La app solo reproduce la pauta: no la calcula ni la modifica.
class Treatment {
  const Treatment({
    this.id,
    required this.medication,
    required this.dose,
    required this.times,
    required this.startDate,
    this.endDate,
    this.notes = '',
    required this.createdAt,
  });

  final int? id;
  final String medication;
  final String dose;
  final List<HourMinute> times;
  final DateTime startDate;

  /// Último día del tratamiento (incluido). Null = sin fecha de fin.
  final DateTime? endDate;
  final String notes;
  final DateTime createdAt;

  bool isActiveOn(DateTime day) {
    final d = dateOnly(day);
    if (d.isBefore(dateOnly(startDate))) return false;
    final end = endDate;
    if (end != null && d.isAfter(dateOnly(end))) return false;
    return true;
  }

  /// Tomas de un día concreto, ordenadas por hora.
  List<DateTime> dosesOn(DateTime day) {
    if (!isActiveOn(day)) return const [];
    final d = dateOnly(day);
    final sorted = [...times]..sort();
    return [
      for (final t in sorted) DateTime(d.year, d.month, d.day, t.hour, t.minute),
    ];
  }

  Treatment copyWith({int? id}) => Treatment(
        id: id ?? this.id,
        medication: medication,
        dose: dose,
        times: times,
        startDate: startDate,
        endDate: endDate,
        notes: notes,
        createdAt: createdAt,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'medication': medication,
        'dose': dose,
        'times': times.map((t) => t.format()).join(','),
        'start_date': isoDate(startDate),
        'end_date': endDate == null ? null : isoDate(endDate!),
        'notes': notes,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory Treatment.fromMap(Map<String, Object?> map) {
    final rawTimes = (map['times'] as String?) ?? '';
    return Treatment(
      id: map['id'] as int?,
      medication: map['medication'] as String,
      dose: map['dose'] as String,
      times: [
        for (final part in rawTimes.split(','))
          if (HourMinute.tryParse(part) case final t?) t,
      ],
      startDate: parseIsoDate(map['start_date'] as String),
      endDate: map['end_date'] == null
          ? null
          : parseIsoDate(map['end_date'] as String),
      notes: (map['notes'] as String?) ?? '',
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}

/// Cita médica.
class Appointment {
  const Appointment({
    this.id,
    required this.title,
    required this.dateTime,
    this.place = '',
    this.notes = '',
  });

  final int? id;

  /// Especialidad o motivo, por ejemplo "Cardiología".
  final String title;
  final DateTime dateTime;
  final String place;
  final String notes;

  Appointment copyWith({int? id}) => Appointment(
        id: id ?? this.id,
        title: title,
        dateTime: dateTime,
        place: place,
        notes: notes,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'date_time': dateTime.millisecondsSinceEpoch,
        'place': place,
        'notes': notes,
      };

  factory Appointment.fromMap(Map<String, Object?> map) => Appointment(
        id: map['id'] as int?,
        title: map['title'] as String,
        dateTime:
            DateTime.fromMillisecondsSinceEpoch(map['date_time'] as int),
        place: (map['place'] as String?) ?? '',
        notes: (map['notes'] as String?) ?? '',
      );
}

enum HistoryKind {
  informe('Informe'),
  analitica('Analítica'),
  receta('Receta'),
  prueba('Prueba'),
  otro('Otro');

  const HistoryKind(this.label);
  final String label;

  static HistoryKind fromName(String? name) => HistoryKind.values.firstWhere(
        (k) => k.name == name,
        orElse: () => HistoryKind.otro,
      );
}

/// Entrada del historial personal (lo que el usuario transcribe y confirma).
class HistoryEntry {
  const HistoryEntry({
    this.id,
    required this.date,
    required this.kind,
    required this.title,
    this.content = '',
    required this.createdAt,
  });

  final int? id;
  final DateTime date;
  final HistoryKind kind;
  final String title;
  final String content;
  final DateTime createdAt;

  HistoryEntry copyWith({int? id}) => HistoryEntry(
        id: id ?? this.id,
        date: date,
        kind: kind,
        title: title,
        content: content,
        createdAt: createdAt,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'date': isoDate(date),
        'kind': kind.name,
        'title': title,
        'content': content,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory HistoryEntry.fromMap(Map<String, Object?> map) => HistoryEntry(
        id: map['id'] as int?,
        date: parseIsoDate(map['date'] as String),
        kind: HistoryKind.fromName(map['kind'] as String?),
        title: map['title'] as String,
        content: (map['content'] as String?) ?? '',
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      );
}

/// Clave única de una toma (tratamiento + momento programado).
String doseKey(int treatmentId, DateTime scheduledAt) =>
    '$treatmentId@${scheduledAt.millisecondsSinceEpoch}';
