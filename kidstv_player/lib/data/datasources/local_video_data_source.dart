import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import '../models/category_model.dart';

class LocalVideoDataSource {
  List<CategoryModel>? _memoryCache;

  /// Load categories dengan prioritas:
  /// 1. Memory cache (paling cepat)
  /// 2. Remote JSON dari GitHub (selalu fresh jika ada internet)
  /// 3. Cache lokal di storage (offline fallback)
  /// 4. Bundled asset (fallback terakhir)
  Future<List<CategoryModel>> getCategories({bool forceRefresh = false}) async {
    // 1. Memory cache
    if (!forceRefresh && _memoryCache != null) {
      return _memoryCache!;
    }

    // 2. Coba fetch dari remote
    try {
      final categories = await _fetchFromRemote();
      _memoryCache = categories;
      await _saveToLocalCache(categories);
      return categories;
    } catch (_) {
      // Remote gagal → lanjut ke fallback
    }

    // 3. Coba baca dari local cache
    try {
      final categories = await _loadFromLocalCache();
      if (categories != null) {
        _memoryCache = categories;
        return categories;
      }
    } catch (_) {
      // Cache gagal → lanjut ke asset
    }

    // 4. Fallback: bundled asset
    return _loadFromAsset();
  }

  // ── Remote Fetch ─────────────────────────────────────────────────────────────

  Future<List<CategoryModel>> _fetchFromRemote() async {
    final response = await http
        .get(Uri.parse(AppConstants.remoteJsonUrl))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    return _parseJson(response.body);
  }

  // ── Local Cache ───────────────────────────────────────────────────────────────

  Future<File> _getCacheFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/${AppConstants.cacheFileName}');
  }

  Future<void> _saveToLocalCache(List<CategoryModel> categories) async {
    try {
      final file = await _getCacheFile();
      final data = {
        'cached_at': DateTime.now().toIso8601String(),
        'categories': categories.map((e) => e.toJson()).toList(),
      };
      await file.writeAsString(json.encode(data));
    } catch (_) {
      // Gagal simpan cache — tidak masalah, tidak fatal
    }
  }

  Future<List<CategoryModel>?> _loadFromLocalCache() async {
    final file = await _getCacheFile();
    if (!await file.exists()) return null;

    final content = await file.readAsString();
    final data = json.decode(content) as Map<String, dynamic>;

    // Cek umur cache
    final cachedAt = DateTime.tryParse(data['cached_at'] as String? ?? '');
    if (cachedAt != null) {
      final age = DateTime.now().difference(cachedAt);
      if (age.inHours > AppConstants.cacheMaxAgeHours) {
        return null; // Cache expired, paksa fetch ulang
      }
    }

    return _parseJsonList(data['categories'] as List<dynamic>);
  }

  // ── Asset Fallback ────────────────────────────────────────────────────────────

  Future<List<CategoryModel>> _loadFromAsset() async {
    try {
      final jsonString = await rootBundle.loadString(AppConstants.assetJsonPath);
      return _parseJson(jsonString);
    } catch (e) {
      throw Exception('Gagal memuat data: $e');
    }
  }

  // ── Parse Helper ──────────────────────────────────────────────────────────────

  List<CategoryModel> _parseJson(String jsonString) {
    final jsonData = json.decode(jsonString) as Map<String, dynamic>;
    final categoriesJson = jsonData['categories'] as List<dynamic>;
    return _parseJsonList(categoriesJson);
  }

  List<CategoryModel> _parseJsonList(List<dynamic> list) {
    return list
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  // ── Cache Control ─────────────────────────────────────────────────────────────

  /// Bersihkan memory cache (paksa fetch ulang saat berikutnya)
  void clearMemoryCache() {
    _memoryCache = null;
  }

  /// Hapus local cache dari storage
  Future<void> clearLocalCache() async {
    try {
      final file = await _getCacheFile();
      if (await file.exists()) await file.delete();
      _memoryCache = null;
    } catch (_) {}
  }
}
