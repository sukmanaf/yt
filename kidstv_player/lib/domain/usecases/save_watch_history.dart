import '../../data/models/watch_history_model.dart';
import '../repositories/watch_history_repository.dart';

class SaveWatchHistory {
  final WatchHistoryRepository _repository;

  SaveWatchHistory(this._repository);

  Future<void> execute(WatchHistoryModel history) {
    return _repository.saveHistory(history);
  }
}
