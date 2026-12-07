import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'models.dart';

/// Base de datos local cifrada con SQLCipher.
///
/// Es el ÚNICO sitio donde se guardan datos de salud. No existe ningún
/// servidor: nada de lo que hay aquí sale del dispositivo.
class AppDatabase {
  AppDatabase._(this._db);

  final Database _db;

  static const _fileName = 'doctoria.db';
  static const _version = 1;

  static Future<String> _path() async =>
      p.join(await getDatabasesPath(), _fileName);

  /// Abre (o crea) la base de datos con la clave guardada en el almacén seguro.
  static Future<AppDatabase> open(String password) async {
    final db = await openDatabase(
      await _path(),
      password: password,
      version: _version,
      onCreate: _onCreate,
    );
    return AppDatabase._(db);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE treatments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medication TEXT NOT NULL,
        dose TEXT NOT NULL,
        times TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        notes TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        date_time INTEGER NOT NULL,
        place TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE history_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        kind TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE dose_logs (
        treatment_id INTEGER NOT NULL,
        scheduled_at INTEGER NOT NULL,
        taken_at INTEGER NOT NULL,
        PRIMARY KEY (treatment_id, scheduled_at)
      )
    ''');
  }

  // ---------- Tratamientos ----------

  Future<List<Treatment>> treatments() async {
    final rows = await _db.query('treatments', orderBy: 'medication COLLATE NOCASE');
    return rows.map(Treatment.fromMap).toList();
  }

  Future<Treatment> saveTreatment(Treatment t) async {
    if (t.id == null) {
      final id = await _db.insert('treatments', t.toMap());
      return t.copyWith(id: id);
    }
    await _db.update('treatments', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
    return t;
  }

  Future<void> deleteTreatment(int id) async {
    await _db.transaction((txn) async {
      await txn.delete('dose_logs', where: 'treatment_id = ?', whereArgs: [id]);
      await txn.delete('treatments', where: 'id = ?', whereArgs: [id]);
    });
  }

  // ---------- Tomas ----------

  /// Claves (ver [doseKey]) de las tomas marcadas entre [from] y [to].
  Future<Set<String>> takenDoses(DateTime from, DateTime to) async {
    final rows = await _db.query(
      'dose_logs',
      where: 'scheduled_at >= ? AND scheduled_at < ?',
      whereArgs: [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
    );
    return {
      for (final r in rows)
        doseKey(
          r['treatment_id'] as int,
          DateTime.fromMillisecondsSinceEpoch(r['scheduled_at'] as int),
        ),
    };
  }

  Future<void> setDoseTaken(int treatmentId, DateTime scheduledAt, bool taken) async {
    if (taken) {
      await _db.insert(
        'dose_logs',
        {
          'treatment_id': treatmentId,
          'scheduled_at': scheduledAt.millisecondsSinceEpoch,
          'taken_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      await _db.delete(
        'dose_logs',
        where: 'treatment_id = ? AND scheduled_at = ?',
        whereArgs: [treatmentId, scheduledAt.millisecondsSinceEpoch],
      );
    }
  }

  // ---------- Citas ----------

  Future<List<Appointment>> appointments() async {
    final rows = await _db.query('appointments', orderBy: 'date_time ASC');
    return rows.map(Appointment.fromMap).toList();
  }

  Future<Appointment> saveAppointment(Appointment a) async {
    if (a.id == null) {
      final id = await _db.insert('appointments', a.toMap());
      return a.copyWith(id: id);
    }
    await _db.update('appointments', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
    return a;
  }

  Future<void> deleteAppointment(int id) =>
      _db.delete('appointments', where: 'id = ?', whereArgs: [id]);

  // ---------- Historial ----------

  Future<List<HistoryEntry>> historyEntries() async {
    final rows = await _db.query('history_entries', orderBy: 'date DESC, id DESC');
    return rows.map(HistoryEntry.fromMap).toList();
  }

  Future<HistoryEntry> saveHistoryEntry(HistoryEntry e) async {
    if (e.id == null) {
      final id = await _db.insert('history_entries', e.toMap());
      return e.copyWith(id: id);
    }
    await _db.update('history_entries', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
    return e;
  }

  Future<void> deleteHistoryEntry(int id) =>
      _db.delete('history_entries', where: 'id = ?', whereArgs: [id]);

  // ---------- Ciclo de vida ----------

  Future<void> close() => _db.close();

  /// Borra el archivo de la base de datos del dispositivo.
  static Future<void> deleteFiles() async => deleteDatabase(await _path());
}
