import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'data/program.dart';

/// التبويب الحالي في الشاشة الرئيسية (لتبديل التبويبات من أي مكان).
final ValueNotifier<int> currentTab = ValueNotifier<int>(0);

String dateKey(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

class LogEntry {
  final String date;
  final String title;
  final int minutes;
  final String note;
  final String sessionKey;

  LogEntry(this.date, this.title, this.minutes, this.note, this.sessionKey);

  Map<String, dynamic> toJson() => {
        'date': date,
        'title': title,
        'minutes': minutes,
        'note': note,
        'key': sessionKey,
      };

  static LogEntry fromJson(Map<String, dynamic> j) => LogEntry(
        (j['date'] ?? '').toString(),
        (j['title'] ?? '').toString(),
        (j['minutes'] is int) ? j['minutes'] as int : 0,
        (j['note'] ?? '').toString(),
        (j['key'] ?? '').toString(),
      );
}

/// يحفظ التقدم في ملف داخل مساحة التطبيق الخاصة، بدون أي حزم خارجية.
class Store extends ChangeNotifier {
  Store._();
  static final Store instance = Store._();

  final Map<String, String> completed = {};
  final List<LogEntry> log = [];
  final Set<String> learned = {};
  final Set<String> favorites = {};
  File? _file;

  Future<void> load() async {
    try {
      Directory base;
      try {
        base = Directory('${Directory.systemTemp.parent.path}/mma_data');
        if (!base.existsSync()) base.createSync(recursive: true);
        final probe = File('${base.path}/.probe');
        probe.writeAsStringSync('ok');
      } catch (_) {
        base = Directory('${Directory.systemTemp.path}/mma_data');
        if (!base.existsSync()) base.createSync(recursive: true);
      }
      _file = File('${base.path}/progress.json');
      if (_file!.existsSync()) {
        final raw = _file!.readAsStringSync();
        if (raw.trim().isNotEmpty) {
          final data = jsonDecode(raw) as Map<String, dynamic>;
          final c = data['completed'];
          if (c is Map) {
            c.forEach((k, v) => completed[k.toString()] = v.toString());
          }
          final l = data['log'];
          if (l is List) {
            for (final e in l) {
              if (e is Map) {
                log.add(LogEntry.fromJson(Map<String, dynamic>.from(e)));
              }
            }
          }
          final le = data['learned'];
          if (le is List) learned.addAll(le.map((e) => e.toString()));
          final f = data['favorites'];
          if (f is List) favorites.addAll(f.map((e) => e.toString()));
        }
      }
    } catch (_) {
      // لو حصلت أي مشكلة، التطبيق يشتغل عادي والتقدم يتحفظ في الذاكرة.
    }
  }

  void _save() {
    notifyListeners();
    try {
      _file?.writeAsStringSync(jsonEncode({
        'completed': completed,
        'log': log.map((e) => e.toJson()).toList(),
        'learned': learned.toList(),
        'favorites': favorites.toList(),
      }));
    } catch (_) {}
  }

  bool isDone(String key) => completed.containsKey(key);

  void completeSession(String key, String title, int minutes, String note) {
    final today = dateKey(DateTime.now());
    if (key.isNotEmpty) completed[key] = today;
    log.insert(0, LogEntry(today, title, minutes, note, key));
    _save();
  }

  void logFreeWorkout(String title, int minutes, String note) {
    completeSession('', title, minutes, note);
  }

  void uncomplete(String key) {
    completed.remove(key);
    _save();
  }

  void deleteLog(int index) {
    if (index >= 0 && index < log.length) {
      log.removeAt(index);
      _save();
    }
  }

  void toggleLearned(String id) {
    if (!learned.remove(id)) learned.add(id);
    _save();
  }

  void toggleFavorite(String id) {
    if (!favorites.remove(id)) favorites.add(id);
    _save();
  }

  void resetAll() {
    completed.clear();
    log.clear();
    learned.clear();
    favorites.clear();
    _save();
  }

  int get totalMinutes => log.fold(0, (s, e) => s + e.minutes);

  int get streak {
    final days = log.map((e) => e.date).toSet();
    var d = DateTime.now();
    if (!days.contains(dateKey(d))) {
      d = d.subtract(const Duration(days: 1));
      if (!days.contains(dateKey(d))) return 0;
    }
    var count = 0;
    while (days.contains(dateKey(d))) {
      count++;
      d = d.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get thisWeekCount {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 6));
    var c = 0;
    for (final e in log) {
      final parts = e.date.split('-');
      if (parts.length != 3) continue;
      final d = DateTime(
          int.tryParse(parts[0]) ?? 0, int.tryParse(parts[1]) ?? 1, int.tryParse(parts[2]) ?? 1);
      if (!d.isBefore(start)) c++;
    }
    return c;
  }

  /// أول تمرين لم يكتمل في البرنامج: [الأسبوع، اليوم]
  List<int> get nextSession {
    for (var w = 1; w <= totalWeeks; w++) {
      for (var d = 1; d <= daysPerWeek; d++) {
        if (!isDone('w${w}d$d')) return [w, d];
      }
    }
    return [0, 0];
  }

  int get programDone => completed.keys.where((k) => k.startsWith('w')).length;
}
