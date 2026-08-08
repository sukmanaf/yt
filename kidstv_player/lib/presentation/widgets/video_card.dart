import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/video_model.dart';
import '../../data/models/watch_history_model.dart';
import 'focusable_widget.dart';

class VideoCard extends StatelessWidget {
  final VideoModel video;
  final WatchHistoryModel? history;
  final bool isFocused;
  final VoidCallback onTap;
  final FocusNode? focusNode;
  final int? index;

  const VideoCard({
    super.key,
    required this.video,
    required this.onTap,
    this.history,
    this.isFocused = false,
    this.focusNode,
    this.index,
  });

  bool get _isCompleted => history?.isCompleted ?? false;
  bool get _isInProgress => history?.isInProgress ?? false;
  double get _progress => history?.watchPercentage ?? 0.0;

  @override
  Widget build(BuildContext context) {
    return FocusableWidget(
      focusNode: focusNode,
      onEnter: onTap,
      borderRadius: AppDimensions.radiusLG,
      child: _CardContent(
        video: video,
        isCompleted: _isCompleted,
        isInProgress: _isInProgress,
        progress: _progress,
        isFocused: isFocused,
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  final VideoModel video;
  final bool isCompleted;
  final bool isInProgress;
  final double progress;
  final bool isFocused;

  const _CardContent({
    required this.video,
    required this.isCompleted,
    required this.isInProgress,
    required this.progress,
    required this.isFocused,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Thumbnail 16:9 ─────────────────────────────────────────────────
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildThumbnail(),
                // Gradient bottom
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.cardOverlay),
                  ),
                ),
                // Badges top-left: Ep Number
                Positioned(
                  top: AppDimensions.spacingXS,
                  left: AppDimensions.spacingXS,
                  child: _buildEpisodeBadge(),
                ),
                // Badge top-right: HD / Status
                Positioned(
                  top: AppDimensions.spacingXS,
                  right: AppDimensions.spacingXS,
                  child: Row(
                    children: [
                      _buildHdBadge(),
                      const SizedBox(width: AppDimensions.spacingXXS),
                      _buildStatusBadge(),
                    ],
                  ),
                ),
                // Play icon di tengah (saat focused)
                if (isFocused)
                  const Center(
                    child: Icon(
                      Icons.play_circle_filled_rounded,
                      color: AppColors.secondary,
                      size: AppDimensions.iconXXL,
                    ),
                  ),
                // Duration bottom-right
                Positioned(
                  bottom: AppDimensions.spacingXS,
                  right: AppDimensions.spacingXS,
                  child: _buildDuration(),
                ),
                // Progress bar di bawah (jika in-progress)
                if (isInProgress)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildProgressBar(),
                  ),
              ],
            ),
          ),

          // ── Info ───────────────────────────────────────────────────────────
          _buildInfo(),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    return CachedNetworkImage(
      imageUrl: video.thumbnail,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: AppColors.surface,
        child: const Center(
          child: Icon(
            Icons.movie_rounded,
            color: AppColors.textMuted,
            size: AppDimensions.iconXL,
          ),
        ),
      ),
      errorWidget: (context, url, error) {
        // Coba thumbnail fallback YouTube
        return _buildFallbackThumbnail();
      },
    );
  }

  Widget _buildFallbackThumbnail() {
    return CachedNetworkImage(
      imageUrl: 'https://img.youtube.com/vi/${video.youtubeId}/hqdefault.jpg',
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: AppColors.surface,
        child: const Icon(
          Icons.movie_rounded,
          color: AppColors.textMuted,
          size: AppDimensions.iconXL,
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: AppColors.surface,
        child: const Center(
          child: Icon(
            Icons.broken_image_rounded,
            color: AppColors.textMuted,
            size: AppDimensions.iconXL,
          ),
        ),
      ),
    );
  }

  Widget _buildEpisodeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingXS,
        vertical: AppDimensions.spacingXXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(220),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Text(
        'Ep.${video.episodeNumber}',
        style: AppTextStyles.labelSmall,
      ),
    );
  }

  Widget _buildHdBadge() {
    if (video.quality.toUpperCase() != 'HD') return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingXS,
        vertical: AppDimensions.spacingXXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.success.withAlpha(220),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: const Text(
        AppStrings.hdLabel,
        style: AppTextStyles.labelSmall,
      ),
    );
  }

  Widget _buildStatusBadge() {
    if (isCompleted) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingXS,
          vertical: AppDimensions.spacingXXS,
        ),
        decoration: BoxDecoration(
          color: AppColors.watched.withAlpha(220),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, color: Colors.white, size: 12),
            SizedBox(width: 2),
            Text('Selesai',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ],
        ),
      );
    }
    if (isInProgress) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingXS,
          vertical: AppDimensions.spacingXXS,
        ),
        decoration: BoxDecoration(
          color: AppColors.inProgress.withAlpha(220),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_arrow_rounded, color: Colors.white, size: 12),
            SizedBox(width: 2),
            Text('Lanjut',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ],
        ),
      );
    }
    // Belum ditonton
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingXS,
        vertical: AppDimensions.spacingXXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.unwatched.withAlpha(180),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.fiber_new_rounded, color: Colors.white, size: 12),
          SizedBox(width: 2),
          Text('Baru',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildDuration() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingXS,
        vertical: AppDimensions.spacingXXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.overlay,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Text(
        video.formattedDuration,
        style: AppTextStyles.labelSmall.copyWith(color: Colors.white),
      ),
    );
  }

  Widget _buildProgressBar() {
    return LinearProgressIndicator(
      value: progress.clamp(0.0, 1.0),
      backgroundColor: Colors.white24,
      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.inProgress),
      minHeight: AppDimensions.playerProgressHeight,
    );
  }

  Widget _buildInfo() {
    return AnimatedContainer(
      duration: AppDimensions.animFast,
      padding: const EdgeInsets.all(AppDimensions.spacingMD),
      color: isFocused
          ? AppColors.primary.withAlpha(20)
          : AppColors.cardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            video.title,
            style: isFocused
                ? AppTextStyles.videoTitle.copyWith(color: AppColors.secondary)
                : AppTextStyles.videoTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppDimensions.spacingXXS),
          Row(
            children: [
              Icon(
                isCompleted
                    ? Icons.check_circle_rounded
                    : isInProgress
                        ? Icons.play_circle_outline_rounded
                        : Icons.radio_button_unchecked_rounded,
                size: AppDimensions.iconXS,
                color: isCompleted
                    ? AppColors.watched
                    : isInProgress
                        ? AppColors.inProgress
                        : AppColors.textSecondary,
              ),
              const SizedBox(width: AppDimensions.spacingXXS),
              Text(
                isCompleted
                    ? AppStrings.watched
                    : isInProgress
                        ? AppStrings.watching
                        : AppStrings.unwatched,
                style: AppTextStyles.videoInfo.copyWith(
                  color: isCompleted
                      ? AppColors.watched
                      : isInProgress
                          ? AppColors.inProgress
                          : AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                video.formattedDuration,
                style: AppTextStyles.videoInfo,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
