import '../../domain/repositories/video_repository.dart';
import '../datasources/local_video_data_source.dart';
import '../models/category_model.dart';
import '../models/video_model.dart';

class VideoRepositoryImpl implements VideoRepository {
  final LocalVideoDataSource _dataSource;

  VideoRepositoryImpl(this._dataSource);

  @override
  Future<List<CategoryModel>> getCategories() async {
    return _dataSource.getCategories();
  }

  @override
  Future<CategoryModel?> getCategoryById(String id) async {
    final categories = await _dataSource.getCategories();
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<VideoModel>> getVideosByCategory(String categoryId) async {
    final category = await getCategoryById(categoryId);
    return category?.videos ?? [];
  }

  @override
  Future<VideoModel?> getVideoById(String videoId) async {
    final categories = await _dataSource.getCategories();
    for (final category in categories) {
      try {
        return category.videos.firstWhere((v) => v.id == videoId);
      } catch (_) {
        continue;
      }
    }
    return null;
  }
}
