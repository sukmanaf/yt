import '../../data/models/watch_history_model.dart';

abstract class WatchHistoryRepository {
  /// Ambil semua riwayat tontonan (key = videoId)
  Future<Map<String, WatchHistoryModel>> getAllHistory();

  /// Ambil riwayat tontonan untuk satu video
  Future<WatchHistoryModel?> getHistoryByVideoId(String videoId);

  /// Simpan atau update riwayat tontonan
  Future<void> saveHistory(WatchHistoryModel history);

  /// Hapus riwayat tontonan untuk satu video
  Future<void> deleteHistory(String videoId);

  /// Hapus semua riwayat tontonan
  Future<void> clearAllHistory();
}
