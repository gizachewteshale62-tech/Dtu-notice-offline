import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/notice_entry.dart';

/// Persists saved notice history locally using `shared_preferences`.
class HistoryService {
  const HistoryService();

  static const String _storageKey = 'dtu_notice_offline_history_v1';
  static const int _maxEntries = 100;

  Future<List<NoticeEntry>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? const <String>[];
    final entries = <NoticeEntry>[];

    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          entries.add(NoticeEntry.fromJson(decoded));
        }
      } catch (_) {
        // Skip malformed legacy items instead of crashing history view.
      }
    }

    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  Future<void> saveEntry(NoticeEntry entry) async {
    final current = await loadAll();
    final updated = <NoticeEntry>[
      entry,
      ...current.where((item) => item.id != entry.id),
    ];
    if (updated.length > _maxEntries) {
      updated.removeRange(_maxEntries, updated.length);
    }
    await _persist(updated);
  }

  Future<void> deleteById(String id) async {
    final current = await loadAll();
    final updated = current.where((item) => item.id != id).toList();
    await _persist(updated);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  Future<void> _persist(List<NoticeEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        entries.map((entry) => jsonEncode(entry.toJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
  }
}
