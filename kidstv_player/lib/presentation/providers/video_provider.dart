import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_video_data_source.dart';
import '../../data/models/category_model.dart';
import '../../data/models/video_model.dart';
import '../../data/repositories/video_repository_impl.dart';
import '../../domain/repositories/video_repository.dart';

// ── Datasource & Repository Providers ────────────────────────────────────────

final localVideoDataSourceProvider = Provider<LocalVideoDataSource>((ref) {
  return LocalVideoDataSource();
});

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  final dataSource = ref.watch(localVideoDataSourceProvider);
  return VideoRepositoryImpl(dataSource);
});

// ── Data Providers ────────────────────────────────────────────────────────────

/// Semua kategori dari JSON
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final repo = ref.watch(videoRepositoryProvider);
  return repo.getCategories();
});

/// Kategori yang dipilih (navigasi ke Category Detail)
final selectedCategoryIdProvider = StateProvider<String?>((ref) => null);

/// Detail kategori berdasarkan ID
final categoryDetailProvider =
    FutureProvider.family<CategoryModel?, String>((ref, categoryId) async {
  final repo = ref.watch(videoRepositoryProvider);
  return repo.getCategoryById(categoryId);
});

/// Daftar video dalam satu kategori
final videosByCategoryProvider =
    FutureProvider.family<List<VideoModel>, String>((ref, categoryId) async {
  final repo = ref.watch(videoRepositoryProvider);
  return repo.getVideosByCategory(categoryId);
});

/// Video yang sedang dipilih/diputar
final selectedVideoIdProvider = StateProvider<String?>((ref) => null);

/// Detail satu video berdasarkan ID
final videoDetailProvider =
    FutureProvider.family<VideoModel?, String>((ref, videoId) async {
  final repo = ref.watch(videoRepositoryProvider);
  return repo.getVideoById(videoId);
});
