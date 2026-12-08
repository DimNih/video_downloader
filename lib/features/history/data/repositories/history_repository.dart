import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_entry.dart';

class HistoryRepository {
  static const _key = 'download_history';
  static const int maxEntries = 50;

  Future<List<HistoryEntry>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final items = <HistoryEntry>[];
    for (final entry in raw) {
      try {
        final decoded = json.decode(entry);
        if (decoded is Map<String, dynamic>) {
          items.add(HistoryEntry.fromJson(decoded));
        }
      } catch (_) {
        // Skip corrupted entry
      }
    }
    return items.reversed.toList();
  }

  Future<void> add(HistoryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_key) ?? [];
    current.add(json.encode(entry.toJson()));
    if (current.length > maxEntries) {
      current.removeRange(0, current.length - maxEntries);
    }
    await prefs.setStringList(_key, current);
  }

  Future<void> removeById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_key) ?? [];
    current.removeWhere((raw) {
      try {
        final decoded = json.decode(raw) as Map<String, dynamic>;
        return decoded['id']?.toString() == id ||
            decoded['timestamp']?.toString() == id;
      } catch (_) {
        return false;
      }
    });
    await prefs.setStringList(_key, current);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

