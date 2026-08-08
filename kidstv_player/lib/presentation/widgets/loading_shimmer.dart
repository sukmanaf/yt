import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

/// Shimmer loading placeholder untuk category card (Home Screen)
class CategoryCardShimmer extends StatelessWidget {
  const CategoryCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        width: AppDimensions.categoryCardWidth,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail placeholder
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.shimmerHighlight,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppDimensions.radiusLG),
                    topRight: Radius.circular(AppDimensions.radiusLG),
                  ),
                ),
              ),
            ),
            // Info placeholder
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingMD),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 22,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerHighlight,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSM),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXS),
                  Container(
                    height: 16,
                    width: 80,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerHighlight,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSM),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer loading placeholder untuk video card (Category Detail)
class VideoCardShimmer extends StatelessWidget {
  const VideoCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail 16:9
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.shimmerHighlight,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppDimensions.radiusLG),
                    topRight: Radius.circular(AppDimensions.radiusLG),
                  ),
                ),
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingMD),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 18,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerHighlight,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSM),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXS),
                  Container(
                    height: 18,
                    width: 200,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerHighlight,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSM),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingSM),
                  Container(
                    height: 14,
                    width: 120,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerHighlight,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSM),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grid shimmer untuk Home Screen — 8 category card shimmer
class HomeCategoryShimmer extends StatelessWidget {
  final int count;

  const HomeCategoryShimmer({super.key, this.count = 8});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppDimensions.gridPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppDimensions.homeGridColumns,
        crossAxisSpacing: AppDimensions.gridSpacing,
        mainAxisSpacing: AppDimensions.gridSpacing,
        childAspectRatio: AppDimensions.categoryCardAspectRatio,
      ),
      itemCount: count,
      itemBuilder: (_, __) => const CategoryCardShimmer(),
    );
  }
}

/// Grid shimmer untuk Category Detail — 4 video card shimmer
class CategoryVideoShimmer extends StatelessWidget {
  final int count;

  const CategoryVideoShimmer({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppDimensions.gridPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppDimensions.categoryGridColumns,
        crossAxisSpacing: AppDimensions.gridSpacing,
        mainAxisSpacing: AppDimensions.gridSpacing,
      ),
      itemCount: count,
      itemBuilder: (_, __) => const VideoCardShimmer(),
    );
  }
}
