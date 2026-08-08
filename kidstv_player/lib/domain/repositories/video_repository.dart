import '../../data/models/category_model.dart';
import '../../data/models/video_model.dart';

abstract class VideoRepository {
  /// Ambil semua kategori beserta video di dalamnya
  Future<List<CategoryModel>> getCategories();

  /// Ambil satu kategori berdasarkan ID
  Future<CategoryModel?> getCategoryById(String id);

  /// Ambil semua video dalam satu kategori
  Future<List<VideoModel>> getVideosByCategory(String categoryId);

  /// Ambil satu video berdasarkan ID
  Future<VideoModel?> getVideoById(String videoId);
}
