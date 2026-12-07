import 'package:flutter/widgets.dart';

import 'database.dart';
import 'models.dart';

/// Estado de la app en memoria. Las pantallas lo leen con [AppScope.of].
class AppData extends ChangeNotifier {
  AppData(this.db);

  final AppDatabase db;

  List<Treatment> treatments = const [];
  List<Appointment> appointments = const [];
  List<HistoryEntry> history = const [];

  /// Tomas marcadas hoy (claves de [doseKey]).
  Set<String> takenToday = const {};

  Future<void> loadAll() async {
    treatments = await db.treatments();
    appointments = await db.appointments();
    history = await db.historyEntries();
    await _loadTakenToday();
    notifyListeners();
  }

  Future<void> _loadTakenToday() async {
    final today = dateOnly(DateTime.now());
    takenToday = await db.takenDoses(today, today.add(const Duration(days: 1)));
  }

  // Tratamientos
  Future<void> saveTreatment(Treatment t) async {
    await db.saveTreatment(t);
    treatments = await db.treatments();
    notifyListeners();
  }

  Future<void> deleteTreatment(int id) async {
    await db.deleteTreatment(id);
    treatments = await db.treatments();
    await _loadTakenToday();
    notifyListeners();
  }

  Future<void> setDoseTaken(int treatmentId, DateTime at, bool taken) async {
    await db.setDoseTaken(treatmentId, at, taken);
    await _loadTakenToday();
    notifyListeners();
  }

  // Citas
  Future<void> saveAppointment(Appointment a) async {
    await db.saveAppointment(a);
    appointments = await db.appointments();
    notifyListeners();
  }

  Future<void> deleteAppointment(int id) async {
    await db.deleteAppointment(id);
    appointments = await db.appointments();
    notifyListeners();
  }

  // Historial
  Future<void> saveHistoryEntry(HistoryEntry e) async {
    await db.saveHistoryEntry(e);
    history = await db.historyEntries();
    notifyListeners();
  }

  Future<void> deleteHistoryEntry(int id) async {
    await db.deleteHistoryEntry(id);
    history = await db.historyEntries();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppData> {
  const AppScope({super.key, required AppData data, required super.child})
      : super(notifier: data);

  static AppData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Para usar dentro de callbacks (no se suscribe a cambios).
  static AppData read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
