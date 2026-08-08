import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_router.dart';
import '../../core/navigation/tv_focus_manager.dart';
import '../../data/models/video_model.dart';
import '../providers/video_provider.dart';
import '../providers/watch_history_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/loading_shimmer.dart';
import '../widgets/video_card.dart';

class CategoryDetailScreen extends ConsumerStatefulWidget {
  final String categoryId;

  const CategoryDetailScreen({super.key, required this.categoryId});

  @override
  ConsumerState<CategoryDetailScreen> createState() =>
      _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen> {
  int _focusedIndex = 0;
  final List<FocusNode> _focusNodes = [];
  TVFocusManager? _focusManager;

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _initFocusNodes(int count) {
    if (_focusNodes.length == count) return;

    for (final node in _focusNodes) {
      node.dispose();
    }
    _focusNodes.clear();

    for (int i = 0; i < count; i++) {
      _focusNodes.add(FocusNode());
    }

    _focusManager = TVFocusManager.categoryGrid(itemCount: count);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focusNodes.isNotEmpty) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  void _moveFocus(int newIndex) {
    if (newIndex < 0 || newIndex >= _focusNodes.length) return;
    setState(() => _focusedIndex = newIndex);
    _focusNodes[newIndex].requestFocus();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (_focusManager == null) return;
    _focusManager!.handleKeyEvent(
      event,
      _focusedIndex,
      onMoveTo: _moveFocus,
      onBack: () => context.pop(),
    );
  }

  /// Sort video: unwatched/in-progress di atas, watched/selesai di bawah
  List<VideoModel> _sortVideos(
    List<VideoModel> videos,
    Map<String, dynamic> historyMap,
  ) {
    final sorted = List<VideoModel>.from(videos);
    sorted.sort((a, b) {
      final histA = historyMap[a.id];
      final histB = historyMap[b.id];

      final aCompleted = histA?.isCompleted ?? false;
      final bCompleted = histB?.isCompleted ?? false;

      // Completed → ke bawah
      if (aCompleted && !bCompleted) return 1;
      if (!aCompleted && bCompleted) return -1;

      // Sama-sama belum completed: urutkan berdasarkan episode
      return a.episodeNumber.compareTo(b.episodeNumber);
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final categoryAsync = ref.watch(categoryDetailProvider(widget.categoryId));
    final videosAsync = ref.watch(videosByCategoryProvider(widget.categoryId));
    final watchHistory = ref.watch(watchHistoryProvider);

    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: KidsTVAppBar(
          title: categoryAsync.when(
            data: (cat) =>
                '${cat?.name ?? ''} · ${cat?.videoCount ?? 0} ${AppStrings.episodesCount}',
            loading: () => AppStrings.loading,
            error: (_, __) => AppStrings.errorLoadData,
          ),
          showBack: true,
          onBack: () => context.pop(),
        ),
        body: videosAsync.when(
          loading: () => const CategoryVideoShimmer(),
          error: (error, _) => _buildError(error.toString()),
          data: (videos) {
            if (videos.isEmpty) return _buildEmpty();
            final sorted = _sortVideos(videos, watchHistory);
            _initFocusNodes(sorted.length);
            return _buildGrid(sorted, watchHistory);
          },
        ),
      ),
    );
  }

  Widget _buildGrid(List<VideoModel> videos, Map<String, dynamic> historyMap) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppDimensions.gridPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppDimensions.categoryGridColumns,
        crossAxisSpacing: AppDimensions.gridSpacing,
        mainAxisSpacing: AppDimensions.gridSpacing,
        childAspectRatio: 16 / 10,
      ),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        final history = historyMap[video.id];
        return VideoCard(
          video: video,
          history: history,
          focusNode: index < _focusNodes.length ? _focusNodes[index] : null,
          isFocused: _focusedIndex == index,
          index: index,
          onTap: () => context.push(
            AppRoutes.playerPath(video.id, widget.categoryId),
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.movie_outlined,
              color: AppColors.textMuted, size: AppDimensions.iconXXL),
          SizedBox(height: AppDimensions.spacingLG),
          Text(
            AppStrings.noVideos,
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.error, size: AppDimensions.iconXXL),
          const SizedBox(height: AppDimensions.spacingLG),
          const Text(
            AppStrings.errorLoadData,
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppDimensions.spacingMD),
          Text(message,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 18)),
          const SizedBox(height: AppDimensions.spacingXL),
          ElevatedButton.icon(
            onPressed: () =>
                ref.refresh(videosByCategoryProvider(widget.categoryId)),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text(AppStrings.retry),
          ),
        ],
      ),
    );
  }
}
