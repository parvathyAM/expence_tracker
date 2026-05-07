import 'package:flutter/foundation.dart';
import '../models/reminder.dart';
import '../database/database_helper.dart';

class ReminderProvider with ChangeNotifier {
  List<Reminder> _reminders = [];
  bool _isLoading = false;

  List<Reminder> get reminders => _reminders;
  bool get isLoading => _isLoading;

  Future<void> loadReminders() async {
    _isLoading = true;
    notifyListeners();

    try {
      _reminders = await DatabaseHelper.instance.getAllReminders();
    } catch (e) {
      debugPrint('Error loading reminders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addReminder(Reminder reminder) async {
    try {
      await DatabaseHelper.instance.insertReminder(reminder);
      _reminders.add(reminder);
      _reminders.sort((a, b) => a.date.compareTo(b.date));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding reminder: $e');
      rethrow;
    }
  }

  Future<void> updateReminder(Reminder reminder) async {
    try {
      await DatabaseHelper.instance.updateReminder(reminder);
      final index = _reminders.indexWhere((r) => r.id == reminder.id);
      if (index != -1) {
        _reminders[index] = reminder;
        _reminders.sort((a, b) => a.date.compareTo(b.date));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating reminder: $e');
      rethrow;
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      await DatabaseHelper.instance.deleteReminder(id);
      _reminders.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting reminder: $e');
      rethrow;
    }
  }

  Future<void> toggleReminderStatus(String id) async {
    final reminder = _reminders.firstWhere((r) => r.id == id);
    reminder.isCompleted = !reminder.isCompleted;
    await updateReminder(reminder);
  }
}
