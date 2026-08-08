import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_router.dart';
import '../../data/models/video_model.dart';
import '../../data/models/watch_history_model.dart';
import '../providers/settings_provider.dart';
import '../providers/video_provider.dart';
import '../providers/watch_history_provider.dart';
import '../widgets/focusable_widget.dart';
import '../widgets/video_player_widget.dart';

class VideoPlayerScreen extends ConsumerStatefulWidget {
  final String videoId;
  final String categoryId;

  const VideoPlayerScreen({
    super.key,
    required this.videoId,
    required this.categoryId,
  });

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  final GlobalKey<VideoPlayerWidgetState> _playerKey = GlobalKey();

  bool _showControls = true;
  bool _showNextPanel = false;
  Timer? _hideControlsTimer;

  int _nextPanelFocusIndex = 0;
  final List<FocusNode> _nextPanelFocusNodes = [];

  // Countdown timer for next video
  bool _showCountdown = false;
  int _countdownSeconds = 5;
  Timer? _countdownTimer;
  VideoModel? _nextVideoToPlay;

  @override
  void initState() {
    super.initState();
    _startHideControlsTimer();
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _countdownTimer?.cancel();
    for (final node in _nextPanelFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(AppDimensions.autoHideControls, () {
      if (mounted && !_showNextPanel && !_showCountdown) {
        setState(() => _showControls = false);
      }
    });
  }

  void _wakeControls() {
    setState(() => _showControls = true);
    _startHideControlsTimer();
  }

  void _saveProgress(VideoModel video, int currentSeconds, int totalDuration) {
    if (totalDuration <= 0) return;
    final percentage = (currentSeconds / totalDuration).clamp(0.0, 1.0);

    final history = WatchHistoryModel(
      videoId: video.id,
      youtubeId: video.youtubeId,
      title: video.title,
      thumbnail: video.thumbnail,
      duration: totalDuration,
      watchProgress: currentSeconds,
      watchPercentage: percentage,
      lastWatchedAt: DateTime.now(),
      categoryId: widget.categoryId,
      episodeNumber: video.episodeNumber,
    );

    ref.read(watchHistoryProvider.notifier).saveProgress(history);
  }

  void _onVideoEnded(VideoModel currentVideo, List<VideoModel> categoryVideos) {
    final settings = ref.read(settingsProvider);
    if (!settings.autoPlayNext) return;

    // Find next episode
    final sorted = _getSortedVideos(categoryVideos);
    final currentIndex = sorted.indexWhere((v) => v.id == currentVideo.id);
    if (currentIndex != -1 && currentIndex + 1 < sorted.length) {
      _nextVideoToPlay = sorted[currentIndex + 1];
      _startAutoPlayCountdown();
    }
  }

  void _startAutoPlayCountdown() {
    setState(() {
      _showCountdown = true;
      _countdownSeconds = 5;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds <= 1) {
        timer.cancel();
        _playNextVideo();
      } else {
        setState(() => _countdownSeconds--);
      }
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    setState(() => _showCountdown = false);
  }

  void _playNextVideo() {
    _cancelCountdown();
    if (_nextVideoToPlay != null) {
      context.pushReplacement(
        AppRoutes.playerPath(_nextVideoToPlay!.id, widget.categoryId),
      );
    }
  }

  List<VideoModel> _getSortedVideos(List<VideoModel> videos) {
    final historyMap = ref.read(watchHistoryProvider);
    final sorted = List<VideoModel>.from(videos);
    sorted.sort((a, b) {
      final histA = historyMap[a.id];
      final histB = historyMap[b.id];

      final aCompleted = histA?.isCompleted ?? false;
      final bCompleted = histB?.isCompleted ?? false;

      if (aCompleted && !bCompleted) return 1;
      if (!aCompleted && bCompleted) return -1;
      return a.episodeNumber.compareTo(b.episodeNumber);
    });
    return sorted;
  }

  void _initNextPanelFocusNodes(int count) {
    if (_nextPanelFocusNodes.length == count) return;
    for (final node in _nextPanelFocusNodes) {
      node.dispose();
    }
    _nextPanelFocusNodes.clear();
    for (int i = 0; i < count; i++) {
      _nextPanelFocusNodes.add(FocusNode());
    }
  }

  KeyEventResult _handleKeyEvent(
    KeyEvent event,
    VideoModel? video,
    List<VideoModel> categoryVideos,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;

    if (_showCountdown) {
      if (key == LogicalKeyboardKey.escape ||
          key == LogicalKeyboardKey.goBack) {
        _cancelCountdown();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.select) {
        _playNextVideo();
        return KeyEventResult.handled;
      }
    }

    if (_showNextPanel) {
      final sorted = _getSortedVideos(categoryVideos);
      if (key == LogicalKeyboardKey.arrowLeft) {
        if (_nextPanelFocusIndex > 0) {
          setState(() => _nextPanelFocusIndex--);
          _nextPanelFocusNodes[_nextPanelFocusIndex].requestFocus();
        }
        return KeyEventResult.handled;
      } else if (key == LogicalKeyboardKey.arrowRight) {
        if (_nextPanelFocusIndex + 1 < sorted.length) {
          setState(() => _nextPanelFocusIndex++);
          _nextPanelFocusNodes[_nextPanelFocusIndex].requestFocus();
        }
        return KeyEventResult.handled;
      } else if (key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.escape ||
          key == LogicalKeyboardKey.goBack) {
        setState(() => _showNextPanel = false);
        _wakeControls();
        return KeyEventResult.handled;
      } else if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.select) {
        final selected = sorted[_nextPanelFocusIndex];
        setState(() => _showNextPanel = false);
        context.pushReplacement(
          AppRoutes.playerPath(selected.id, widget.categoryId),
        );
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    // Default Player Key Navigation
    _wakeControls();

    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.space) {
      _playerKey.currentState?.togglePlayPause();
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _playerKey.currentState?.seekRelative(-10);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _playerKey.currentState?.seekRelative(10);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowDown) {
      final sorted = _getSortedVideos(categoryVideos);
      _initNextPanelFocusNodes(sorted.length);
      setState(() {
        _showNextPanel = true;
        _showControls = true;
        _nextPanelFocusIndex = 0;
      });
      if (_nextPanelFocusNodes.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _nextPanelFocusNodes[0].requestFocus();
        });
      }
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.goBack) {
      context.pop();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final videoAsync = ref.watch(videoDetailProvider(widget.videoId));
    final categoryVideosAsync =
        ref.watch(videosByCategoryProvider(widget.categoryId));

    final categoryVideos = categoryVideosAsync.value ?? [];
    final initialHistory = ref.watch(videoHistoryProvider(widget.videoId));
    final startAt = initialHistory?.watchProgress ?? 0;

    return videoAsync.when(
      loading: () => const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 64),
              const SizedBox(height: 16),
              const Text(
                AppStrings.errorLoadVideo,
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text(AppStrings.back),
              ),
            ],
          ),
        ),
      ),
      data: (video) {
        if (video == null) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    AppStrings.errorLoadVideo,
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: const Text(AppStrings.back),
                  ),
                ],
              ),
            ),
          );
        }

        return KeyboardListener(
          focusNode: FocusNode()..requestFocus(),
          onKeyEvent: (evt) => _handleKeyEvent(evt, video, categoryVideos),
          child: Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                // 1. YouTube Video Player Component
                VideoPlayerWidget(
                  key: _playerKey,
                  youtubeId: video.youtubeId,
                  autoPlay: true,
                  startAtSeconds: startAt,
                  onProgress: (current, duration) {
                    _saveProgress(video, current, duration);
                  },
                  onEnded: () {
                    _onVideoEnded(video, categoryVideos);
                  },
                ),

                // 2. Custom Overlay Controls (Top & Bottom Bars)
                if (_showControls && !_showNextPanel)
                  _buildControlsOverlay(video),

                // 3. Next Video Slide-up Bottom Panel
                if (_showNextPanel) _buildNextVideoPanel(categoryVideos),

                // 4. Auto-play Countdown Overlay
                if (_showCountdown) _buildCountdownOverlay(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildControlsOverlay(VideoModel video) {
    final playerState = _playerKey.currentState;
    final currentTime = playerState?.currentTime ?? 0;
    final duration = playerState?.duration ?? video.duration;
    final isPlaying = playerState?.isPlaying ?? true;

    final progressRatio =
        duration > 0 ? (currentTime / duration).clamp(0.0, 1.0) : 0.0;

    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xCC000000),
              Colors.transparent,
              Colors.transparent,
              Color(0xEE000000),
            ],
            stops: [0.0, 0.25, 0.7, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          children: [
            // Top Bar
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.white, size: 28),
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Episode ${video.episodeNumber} · ${video.quality}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Bottom Bar Controls & Progress
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.replay_10_rounded,
                          color: Colors.white, size: 36),
                      onPressed: () =>
                          _playerKey.currentState?.seekRelative(-10),
                    ),
                    const SizedBox(width: 24),
                    IconButton(
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_filled_rounded,
                        color: AppColors.secondary,
                        size: 56,
                      ),
                      onPressed: () =>
                          _playerKey.currentState?.togglePlayPause(),
                    ),
                    const SizedBox(width: 24),
                    IconButton(
                      icon: const Icon(Icons.forward_10_rounded,
                          color: Colors.white, size: 36),
                      onPressed: () =>
                          _playerKey.currentState?.seekRelative(10),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Seek Progress bar
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 8),
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: AppColors.secondary,
                  ),
                  child: Slider(
                    value: progressRatio,
                    onChanged: (val) {
                      final target = (val * duration).toInt();
                      _playerKey.currentState?.seekTo(target);
                    },
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(currentTime),
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.arrow_downward_rounded,
                            color: AppColors.secondary, size: 18),
                        SizedBox(width: 4),
                        Text(
                          'Tekan BAWAH untuk episode berikutnya',
                          style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Text(
                      _formatDuration(duration),
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextVideoPanel(List<VideoModel> categoryVideos) {
    final sorted = _getSortedVideos(categoryVideos);
    final historyMap = ref.watch(watchHistoryProvider);

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: 260,
      child: Container(
        color: const Color(0xFF161B22),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.video_library_rounded,
                    color: AppColors.secondary, size: 24),
                SizedBox(width: 8),
                Text(
                  '▶ Berikutnya dalam Kategori Ini',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                Spacer(),
                Text(
                  'Tekan ATAS / BACK untuk menutup',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: sorted.length,
                itemBuilder: (context, index) {
                  final vid = sorted[index];
                  final isFocused = _nextPanelFocusIndex == index;
                  final hist = historyMap[vid.id];
                  final isDone = hist?.isCompleted ?? false;

                  return Container(
                    width: 220,
                    margin: const EdgeInsets.only(right: 16),
                    child: FocusableWidget(
                      focusNode: index < _nextPanelFocusNodes.length
                          ? _nextPanelFocusNodes[index]
                          : null,
                      onEnter: () {
                        setState(() => _showNextPanel = false);
                        context.pushReplacement(
                            AppRoutes.playerPath(vid.id, widget.categoryId));
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  vid.thumbnail,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      Container(color: Colors.grey[800]),
                                ),
                                if (isDone)
                                  Container(
                                    color: Colors.black54,
                                    child: const Center(
                                      child: Icon(Icons.check_circle_rounded,
                                          color: AppColors.success, size: 36),
                                    ),
                                  ),
                                Positioned(
                                  bottom: 6,
                                  right: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    color: Colors.black87,
                                    child: Text(
                                      vid.formattedDuration,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            vid.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isFocused
                                  ? AppColors.secondary
                                  : Colors.white,
                              fontSize: 14,
                              fontWeight: isFocused
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountdownOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black87,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Episode Berikutnya',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (_nextVideoToPlay != null)
                Text(
                  _nextVideoToPlay!.title,
                  style:
                      const TextStyle(color: AppColors.secondary, fontSize: 22),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 24),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 90,
                    height: 90,
                    child: CircularProgressIndicator(
                      value: _countdownSeconds / 5.0,
                      color: AppColors.secondary,
                      backgroundColor: Colors.white24,
                      strokeWidth: 6,
                    ),
                  ),
                  Text(
                    '$_countdownSeconds',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _playNextVideo,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary),
                    child: const Text('Putar Sekarang'),
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton(
                    onPressed: _cancelCountdown,
                    style:
                        OutlinedButton.styleFrom(foregroundColor: Colors.white),
                    child: const Text('Batal'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
