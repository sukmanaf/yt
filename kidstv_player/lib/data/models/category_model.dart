import 'video_model.dart';

class CategoryModel {
  final String id;
  final String name;
  final String thumbnail;
  final String description;
  final int order;
  final List<VideoModel> videos;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
    required this.order,
    required this.videos,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      thumbnail: json['thumbnail'] as String,
      description: json['description'] as String,
      order: json['order'] as int,
      videos: (json['videos'] as List<dynamic>)
          .map((e) => VideoModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'thumbnail': thumbnail,
      'description': description,
      'order': order,
      'videos': videos.map((e) => e.toJson()).toList(),
    };
  }

  /// Jumlah total video dalam kategori ini
  int get videoCount => videos.length;

  /// Thumbnail pertama dari video sebagai fallback
  String get safeThumbnail {
    if (thumbnail.isNotEmpty) return thumbnail;
    if (videos.isNotEmpty) return videos.first.thumbnail;
    return '';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'CategoryModel(id: $id, name: $name, videos: ${videos.length})';
}
