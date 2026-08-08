class VideoModel {
  final String id;
  final String youtubeId;
  final String title;
  final String description;
  final String thumbnail;
  final int duration; // dalam detik
  final String quality;
  final int episodeNumber;
  final DateTime releaseDate;
  final bool isFavorite;

  // Watch History Fields — disimpan di SharedPreferences, bukan dari JSON
  final bool isWatched;
  final int watchProgress; // detik terakhir ditonton
  final DateTime? lastWatchedAt;
  final double watchPercentage; // 0.0 - 1.0

  const VideoModel({
    required this.id,
    required this.youtubeId,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.duration,
    required this.quality,
    required this.episodeNumber,
    required this.releaseDate,
    this.isFavorite = false,
    this.isWatched = false,
    this.watchProgress = 0,
    this.lastWatchedAt,
    this.watchPercentage = 0.0,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'] as String,
      youtubeId: json['youtubeId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      thumbnail: json['thumbnail'] as String,
      duration: json['duration'] as int,
      quality: json['quality'] as String,
      episodeNumber: json['episodeNumber'] as int,
      releaseDate: DateTime.parse(json['releaseDate'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
      // Watch history fields tidak dari JSON, di-load dari SharedPreferences terpisah
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'youtubeId': youtubeId,
      'title': title,
      'description': description,
      'thumbnail': thumbnail,
      'duration': duration,
      'quality': quality,
      'episodeNumber': episodeNumber,
      'releaseDate': releaseDate.toIso8601String().split('T').first,
      'isFavorite': isFavorite,
    };
  }

  VideoModel copyWith({
    String? id,
    String? youtubeId,
    String? title,
    String? description,
    String? thumbnail,
    int? duration,
    String? quality,
    int? episodeNumber,
    DateTime? releaseDate,
    bool? isFavorite,
    bool? isWatched,
    int? watchProgress,
    DateTime? lastWatchedAt,
    double? watchPercentage,
  }) {
    return VideoModel(
      id: id ?? this.id,
      youtubeId: youtubeId ?? this.youtubeId,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnail: thumbnail ?? this.thumbnail,
      duration: duration ?? this.duration,
      quality: quality ?? this.quality,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      releaseDate: releaseDate ?? this.releaseDate,
      isFavorite: isFavorite ?? this.isFavorite,
      isWatched: isWatched ?? this.isWatched,
      watchProgress: watchProgress ?? this.watchProgress,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      watchPercentage: watchPercentage ?? this.watchPercentage,
    );
  }

  // ── Getters: Format ──────────────────────────────────────────────────────────

  /// Durasi dalam format "mm:ss"
  String get formattedDuration {
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Progress tonton dalam format "mm:ss"
  String get formattedWatchProgress {
    final minutes = watchProgress ~/ 60;
    final seconds = watchProgress % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  // ── Getters: YouTube URLs ────────────────────────────────────────────────────

  /// URL embed YouTube untuk WebView player
  String get youtubeEmbedUrl =>
      'https://www.youtube.com/embed/$youtubeId?autoplay=1&enablejsapi=1&rel=0&modestbranding=1';

  /// URL watch YouTube biasa
  String get youtubeWatchUrl => 'https://www.youtube.com/watch?v=$youtubeId';

  /// Daftar URL thumbnail dengan fallback chain
  List<String> get thumbnailUrls => [
        'https://img.youtube.com/vi/$youtubeId/maxresdefault.jpg',
        'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg',
        'https://img.youtube.com/vi/$youtubeId/mqdefault.jpg',
        'https://img.youtube.com/vi/$youtubeId/default.jpg',
      ];

  // ── Getters: Watch Status ────────────────────────────────────────────────────

  /// Video dianggap selesai jika sudah ditonton >= 90%
  bool get isCompleted => watchPercentage >= 0.9;

  /// Video sedang dalam progress (belum selesai tapi sudah mulai)
  bool get isInProgress => watchProgress > 0 && !isCompleted;

  /// Teks status tonton
  String get watchStatusText {
    if (isCompleted) return 'Selesai';
    if (isInProgress) return 'Lanjutkan';
    return 'Belum ditonton';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VideoModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'VideoModel(id: $id, title: $title, youtubeId: $youtubeId)';
}
