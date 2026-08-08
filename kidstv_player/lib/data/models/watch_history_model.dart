class WatchHistoryModel {
  final String videoId;
  final String youtubeId;
  final String title;
  final String thumbnail;
  final int duration; // total durasi video dalam detik
  final int watchProgress; // posisi terakhir dalam detik
  final double watchPercentage; // 0.0 - 1.0
  final DateTime lastWatchedAt;
  final String categoryId;
  final int episodeNumber;

  const WatchHistoryModel({
    required this.videoId,
    required this.youtubeId,
    required this.title,
    required this.thumbnail,
    required this.duration,
    required this.watchProgress,
    required this.watchPercentage,
    required this.lastWatchedAt,
    required this.categoryId,
    required this.episodeNumber,
  });

  factory WatchHistoryModel.fromJson(Map<String, dynamic> json) {
    return WatchHistoryModel(
      videoId: json['videoId'] as String,
      youtubeId: json['youtubeId'] as String,
      title: json['title'] as String,
      thumbnail: json['thumbnail'] as String,
      duration: json['duration'] as int,
      watchProgress: json['watchProgress'] as int,
      watchPercentage: (json['watchPercentage'] as num).toDouble(),
      lastWatchedAt: DateTime.parse(json['lastWatchedAt'] as String),
      categoryId: json['categoryId'] as String,
      episodeNumber: json['episodeNumber'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'videoId': videoId,
      'youtubeId': youtubeId,
      'title': title,
      'thumbnail': thumbnail,
      'duration': duration,
      'watchProgress': watchProgress,
      'watchPercentage': watchPercentage,
      'lastWatchedAt': lastWatchedAt.toIso8601String(),
      'categoryId': categoryId,
      'episodeNumber': episodeNumber,
    };
  }

  WatchHistoryModel copyWith({
    String? videoId,
    String? youtubeId,
    String? title,
    String? thumbnail,
    int? duration,
    int? watchProgress,
    double? watchPercentage,
    DateTime? lastWatchedAt,
    String? categoryId,
    int? episodeNumber,
  }) {
    return WatchHistoryModel(
      videoId: videoId ?? this.videoId,
      youtubeId: youtubeId ?? this.youtubeId,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
      duration: duration ?? this.duration,
      watchProgress: watchProgress ?? this.watchProgress,
      watchPercentage: watchPercentage ?? this.watchPercentage,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      categoryId: categoryId ?? this.categoryId,
      episodeNumber: episodeNumber ?? this.episodeNumber,
    );
  }

  /// Video dianggap selesai jika >= 90%
  bool get isCompleted => watchPercentage >= 0.9;

  /// Sedang di-progress (sudah mulai tapi belum selesai)
  bool get isInProgress => watchProgress > 0 && !isCompleted;

  /// Progress dalam format "mm:ss"
  String get formattedProgress {
    final m = watchProgress ~/ 60;
    final s = watchProgress % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WatchHistoryModel &&
          runtimeType == other.runtimeType &&
          videoId == other.videoId;

  @override
  int get hashCode => videoId.hashCode;

  @override
  String toString() =>
      'WatchHistoryModel(videoId: $videoId, progress: $watchPercentage)';
}
