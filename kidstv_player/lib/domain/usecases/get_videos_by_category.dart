import '../../data/models/video_model.dart';
import '../repositories/video_repository.dart';

class GetVideosByCategory {
  final VideoRepository _repository;

  GetVideosByCategory(this._repository);

  Future<List<VideoModel>> execute(String categoryId) {
    return _repository.getVideosByCategory(categoryId);
  }
}
