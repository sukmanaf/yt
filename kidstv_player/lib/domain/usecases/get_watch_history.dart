import '../../data/models/watch_history_model.dart';
import '../repositories/watch_history_repository.dart';

class GetWatchHistory {
  final WatchHistoryRepository _repository;

  GetWatchHistory(this._repository);

  /// Ambil semua riwayat tontonan
  Future<Map<String, WatchHistoryModel>> execute() {
    return _repository.getAllHistory();
  }

  /// Ambil riwayat tontonan untuk satu video
  Future<WatchHistoryModel?> executeForVideo(String videoId) {
    return _repository.getHistoryByVideoId(videoId);
  }
}
