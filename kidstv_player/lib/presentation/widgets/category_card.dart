import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category_model.dart';
import 'focusable_widget.dart';

class CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final bool isFocused;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.isFocused = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return FocusableWidget(
      focusNode: focusNode,
      onEnter: onTap,
      borderRadius: AppDimensions.radiusLG,
      child: _CardContent(category: category, isFocused: isFocused),
    );
  }
}

class _CardContent extends StatelessWidget {
  final CategoryModel category;
  final bool isFocused;

  const _CardContent({required this.category, required this.isFocused});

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
          // ── Thumbnail ──────────────────────────────────────────────────────
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildThumbnail(),
                // Gradient overlay bawah
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.cardOverlay,
                  ),
                ),
                // Icon TV di tengah (subtle)
                if (!isFocused)
                  const Positioned(
                    bottom: AppDimensions.spacingMD,
                    right: AppDimensions.spacingMD,
                    child: Icon(
                      Icons.play_circle_outline_rounded,
                      color: Colors.white54,
                      size: AppDimensions.iconLG,
                    ),
                  ),
                if (isFocused)
                  const Positioned(
                    bottom: AppDimensions.spacingMD,
                    right: AppDimensions.spacingMD,
                    child: Icon(
                      Icons.play_circle_filled_rounded,
                      color: AppColors.secondary,
                      size: AppDimensions.iconLG,
                    ),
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
      imageUrl: category.safeThumbnail,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: AppColors.surface,
        child: const Center(
          child: Icon(
            Icons.tv_rounded,
            color: AppColors.textMuted,
            size: AppDimensions.iconXXL,
          ),
        ),
      ),
      errorWidget: (context, url, error) => _buildFallbackThumbnail(),
    );
  }

  Widget _buildFallbackThumbnail() {
    // Warna berbeda untuk setiap kategori berdasarkan order
    final colors = [
      const Color(0xFF0288D1), // Biru
      const Color(0xFF388E3C), // Hijau
      const Color(0xFFE64A19), // Oranye
      const Color(0xFF7B1FA2), // Ungu
      const Color(0xFF00838F), // Teal
      const Color(0xFFC62828), // Merah
      const Color(0xFF37474F), // Abu
      const Color(0xFF558B2F), // Hijau tua
    ];

    final color = colors[(category.order - 1) % colors.length];

    return Container(
      color: color.withAlpha(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.tv_rounded,
            color: color,
            size: AppDimensions.iconXXL,
          ),
          const SizedBox(height: AppDimensions.spacingSM),
          Text(
            category.name,
            style: AppTextStyles.titleMedium.copyWith(color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    return AnimatedContainer(
      duration: AppDimensions.animFast,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMD,
        vertical: AppDimensions.spacingSM,
      ),
      color: isFocused
          ? AppColors.primary.withAlpha(26)
          : AppColors.cardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            category.name,
            style: isFocused
                ? AppTextStyles.categoryName
                    .copyWith(color: AppColors.secondary)
                : AppTextStyles.categoryName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppDimensions.spacingXXS),
          Text(
            '${category.videoCount} ${AppStrings.episodesCount}',
            style: AppTextStyles.categorySubtitle,
          ),
        ],
      ),
    );
  }
}
