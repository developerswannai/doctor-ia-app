import 'package:doctor_ia/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HourMinute', () {
    test('lee formatos habituales', () {
      expect(HourMinute.tryParse('8:00'), const HourMinute(8, 0));
      expect(HourMinute.tryParse('08:30'), const HourMinute(8, 30));
      expect(HourMinute.tryParse('21.15'), const HourMinute(21, 15));
      expect(HourMinute.tryParse('9h00'), const HourMinute(9, 0));
    });

    test('rechaza horas no válidas', () {
      expect(HourMinute.tryParse('24:00'), isNull);
      expect(HourMinute.tryParse('12:60'), isNull);
      expect(HourMinute.tryParse('mañana'), isNull);
      expect(HourMinute.tryParse(''), isNull);
    });

    test('formatea con dos dígitos', () {
      expect(const HourMinute(7, 5).format(), '07:05');
    });
  });

  group('Treatment', () {
    final t = Treatment(
      id: 1,
      medication: 'Omeprazol 20 mg',
      dose: '1 comprimido',
      times: const [HourMinute(20, 0), HourMinute(8, 0)],
      startDate: DateTime(2026, 3, 1),
      endDate: DateTime(2026, 3, 7),
      createdAt: DateTime(2026, 3, 1, 10),
    );

    test('solo está activo entre inicio y fin (incluidos)', () {
      expect(t.isActiveOn(DateTime(2026, 2, 28, 23, 59)), isFalse);
      expect(t.isActiveOn(DateTime(2026, 3, 1)), isTrue);
      expect(t.isActiveOn(DateTime(2026, 3, 7, 22)), isTrue);
      expect(t.isActiveOn(DateTime(2026, 3, 8)), isFalse);
    });

    test('genera las tomas del día ordenadas', () {
      expect(t.dosesOn(DateTime(2026, 3, 3, 15)), [
        DateTime(2026, 3, 3, 8),
        DateTime(2026, 3, 3, 20),
      ]);
      expect(t.dosesOn(DateTime(2026, 3, 10)), isEmpty);
    });

    test('sin fecha de fin sigue activo', () {
      final open = Treatment(
        medication: 'X',
        dose: '1',
        times: const [HourMinute(9, 0)],
        startDate: DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
      );
      expect(open.isActiveOn(DateTime(2030, 1, 1)), isTrue);
    });

    test('se guarda y se recupera igual', () {
      final back = Treatment.fromMap(t.toMap());
      expect(back.id, t.id);
      expect(back.medication, t.medication);
      expect(back.times, t.times);
      expect(back.startDate, t.startDate);
      expect(back.endDate, t.endDate);
      expect(back.createdAt, t.createdAt);
    });
  });

  test('Appointment se guarda y se recupera igual', () {
    final a = Appointment(id: 3, title: 'Cardiología', dateTime: DateTime(2026, 5, 4, 9, 30), place: 'Consulta 12');
    final back = Appointment.fromMap(a.toMap());
    expect(back.title, a.title);
    expect(back.dateTime, a.dateTime);
    expect(back.place, a.place);
  });

  test('HistoryEntry tolera tipos desconocidos', () {
    final e = HistoryEntry(
      id: 1,
      date: DateTime(2026, 2, 1),
      kind: HistoryKind.analitica,
      title: 'Analítica',
      createdAt: DateTime(2026, 2, 1),
    );
    final map = e.toMap()..['kind'] = 'inexistente';
    expect(HistoryEntry.fromMap(map).kind, HistoryKind.otro);
    expect(HistoryEntry.fromMap(e.toMap()).kind, HistoryKind.analitica);
  });

  test('isoDate y parseIsoDate son inversas', () {
    final d = DateTime(2026, 12, 7);
    expect(isoDate(d), '2026-12-07');
    expect(parseIsoDate('2026-12-07'), d);
  });
}
