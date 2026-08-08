import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/repositories/watch_history_repository.dart';
import '../models/watch_history_model.dart';

class WatchHistoryRepositoryImpl implements WatchHistoryRepository {
  static const String _keyPrefix = 'watch_history_';
  static const String _allKeysKey = 'watch_history_all_keys';

  @override
  Future<Map<String, WatchHistoryModel>> getAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final allKeys = prefs.getStringList(_allKeysKey) ?? [];
    final result = <String, WatchHistoryModel>{};

    for (final videoId in allKeys) {
      final jsonStr = prefs.getString('$_keyPrefix$videoId');
      if (jsonStr != null) {
        try {
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          result[videoId] = WatchHistoryModel.fromJson(json);
        } catch (_) {
          // Skip entri yang corrupt
        }
      }
    }

    return result;
  }

  @override
  Future<WatchHistoryModel?> getHistoryByVideoId(String videoId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('$_keyPrefix$videoId');
    if (jsonStr == null) return null;

    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return WatchHistoryModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveHistory(WatchHistoryModel history) async {
    final prefs = await SharedPreferences.getInstance();

    // Simpan data history
    await prefs.setString(
      '$_keyPrefix${history.videoId}',
      jsonEncode(history.toJson()),
    );

    // Update index semua keys
    final allKeys = prefs.getStringList(_allKeysKey) ?? [];
    if (!allKeys.contains(history.videoId)) {
      allKeys.add(history.videoId);
      await prefs.setStringList(_allKeysKey, allKeys);
    }
  }

  @override
  Future<void> deleteHistory(String videoId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyPrefix$videoId');

    final allKeys = prefs.getStringList(_allKeysKey) ?? [];
    allKeys.remove(videoId);
    await prefs.setStringList(_allKeysKey, allKeys);
  }

  @override
  Future<void> clearAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final allKeys = prefs.getStringList(_allKeysKey) ?? [];

    for (final videoId in allKeys) {
      await prefs.remove('$_keyPrefix$videoId');
    }
    await prefs.remove(_allKeysKey);
  }
}
