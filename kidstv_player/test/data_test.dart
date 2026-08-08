import 'package:flutter_test/flutter_test.dart';
import 'package:kidstv_player/data/models/category_model.dart';
import 'package:kidstv_player/data/models/video_model.dart';
import 'package:kidstv_player/data/models/watch_history_model.dart';

void main() {
  group('Model Unit Tests', () {
    test('VideoModel.fromJson parses correctly', () {
      final json = {
        'id': 'doraemon_ep1',
        'youtubeId': 'tT6QEYL2HXI',
        'title': 'Episode 1: Nobita',
        'description': 'Deskripsi test',
        'thumbnail': 'https://img.youtube.com/vi/tT6QEYL2HXI/maxresdefault.jpg',
        'duration': 780,
        'quality': 'HD',
        'episodeNumber': 1,
        'releaseDate': '2024-01-15',
        'isFavorite': false,
      };

      final video = VideoModel.fromJson(json);

      expect(video.id, equals('doraemon_ep1'));
      expect(video.youtubeId, equals('tT6QEYL2HXI'));
      expect(video.formattedDuration, equals('13:00'));
      expect(video.youtubeEmbedUrl, contains('tT6QEYL2HXI'));
    });

    test('CategoryModel.fromJson parses correctly', () {
      final json = {
        'id': 'doraemon',
        'name': 'Doraemon',
        'thumbnail': 'https://img.youtube.com/vi/PLQGWJQv7dA/maxresdefault.jpg',
        'description': 'Kategori Doraemon',
        'order': 1,
        'videos': [
          {
            'id': 'doraemon_ep1',
            'youtubeId': 'tT6QEYL2HXI',
            'title': 'Episode 1',
            'description': 'Desc',
            'thumbnail': 'https://img.youtube.com/vi/tT6QEYL2HXI/maxresdefault.jpg',
            'duration': 780,
            'quality': 'HD',
            'episodeNumber': 1,
            'releaseDate': '2024-01-15',
            'isFavorite': false,
          }
        ]
      };

      final category = CategoryModel.fromJson(json);

      expect(category.id, equals('doraemon'));
      expect(category.videoCount, equals(1));
      expect(category.videos.first.id, equals('doraemon_ep1'));
    });

    test('WatchHistoryModel completion status logic', () {
      final historyIncomplete = WatchHistoryModel(
        videoId: 'v1',
        youtubeId: 'yt1',
        title: 'Title 1',
        thumbnail: 'thumb',
        duration: 1000,
        watchProgress: 400,
        watchPercentage: 0.4,
        lastWatchedAt: DateTime.now(),
        categoryId: 'cat1',
        episodeNumber: 1,
      );

      final historyComplete = historyIncomplete.copyWith(
        watchProgress: 950,
        watchPercentage: 0.95,
      );

      expect(historyIncomplete.isInProgress, isTrue);
      expect(historyIncomplete.isCompleted, isFalse);

      expect(historyComplete.isCompleted, isTrue);
      expect(historyComplete.isInProgress, isFalse);
    });
  });
}
