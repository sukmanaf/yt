import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/watch_history_model.dart';
import '../../data/repositories/watch_history_repository_impl.dart';
import '../../domain/repositories/watch_history_repository.dart';

// ── Repository Provider ───────────────────────────────────────────────────────

final watchHistoryRepositoryProvider = Provider<WatchHistoryRepository>((ref) {
  return WatchHistoryRepositoryImpl();
});

// ── Watch History Notifier ────────────────────────────────────────────────────

class WatchHistoryNotifier
    extends StateNotifier<Map<String, WatchHistoryModel>> {
  final WatchHistoryRepository _repository;

  WatchHistoryNotifier(this._repository) : super({}) {
    _loadAll();
  }

  /// Load semua history dari SharedPreferences saat init
  Future<void> _loadAll() async {
    try {
      final all = await _repository.getAllHistory();
      state = all;
    } catch (_) {
      state = {};
    }
  }

  /// Simpan atau update progress tontonan
  Future<void> saveProgress(WatchHistoryModel history) async {
    await _repository.saveHistory(history);
    // Update state lokal
    state = {
      ...state,
      history.videoId: history,
    };
  }

  /// Ambil history satu video dari state (tanpa async)
  WatchHistoryModel? getForVideo(String videoId) {
    return state[videoId];
  }

  /// Hapus history satu video
  Future<void> deleteForVideo(String videoId) async {
    await _repository.deleteHistory(videoId);
    final newState = Map<String, WatchHistoryModel>.from(state);
    newState.remove(videoId);
    state = newState;
  }

  /// Hapus semua history
  Future<void> clearAll() async {
    await _repository.clearAllHistory();
    state = {};
  }

  /// Cek apakah video sudah ditonton (>= 90%)
  bool isWatched(String videoId) {
    return state[videoId]?.isCompleted ?? false;
  }

  /// Cek apakah video sedang in-progress
  bool isInProgress(String videoId) {
    return state[videoId]?.isInProgress ?? false;
  }

  /// Ambil persentase progress (0.0 - 1.0)
  double getProgress(String videoId) {
    return state[videoId]?.watchPercentage ?? 0.0;
  }

  /// Reload dari storage (untuk refresh manual)
  Future<void> reload() async {
    await _loadAll();
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final watchHistoryProvider =
    StateNotifierProvider<WatchHistoryNotifier, Map<String, WatchHistoryModel>>(
        (ref) {
  final repo = ref.watch(watchHistoryRepositoryProvider);
  return WatchHistoryNotifier(repo);
});

/// Helper: ambil history untuk satu video (select dari map)
final videoHistoryProvider =
    Provider.family<WatchHistoryModel?, String>((ref, videoId) {
  final allHistory = ref.watch(watchHistoryProvider);
  return allHistory[videoId];
});
