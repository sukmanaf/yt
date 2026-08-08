import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';

/// AppBar kustom untuk KidsTV Player — TV-friendly dengan tombol besar
class KidsTVAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBack;
  final bool showSettings;
  final VoidCallback? onBack;
  final VoidCallback? onSettings;
  final Widget? trailing;

  const KidsTVAppBar({
    super.key,
    this.title,
    this.showBack = false,
    this.showSettings = false,
    this.onBack,
    this.onSettings,
    this.trailing,
  });

  @override
  Size get preferredSize => const Size.fromHeight(AppDimensions.appBarHeight);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimensions.appBarHeight,
      padding:
          const EdgeInsets.symmetric(horizontal: AppDimensions.gridPadding),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(
            color: AppColors.surfaceLight.withAlpha(128),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Back Button ─────────────────────────────────────────────────────
          if (showBack) ...[
            _AppBarButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
              tooltip: AppStrings.back,
            ),
            const SizedBox(width: AppDimensions.spacingMD),
          ],

          // ── Logo / Title ─────────────────────────────────────────────────────
          if (!showBack) ...[
            const Icon(
              Icons.tv_rounded,
              color: AppColors.primary,
              size: AppDimensions.iconLG,
            ),
            const SizedBox(width: AppDimensions.spacingSM),
          ],

          Expanded(
            child: Text(
              title ?? AppStrings.appName,
              style: title != null
                  ? AppTextStyles.headlineMedium
                  : AppTextStyles.brandName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // ── Trailing / Settings ──────────────────────────────────────────────
          if (trailing != null) trailing!,
          if (showSettings && trailing == null) ...[
            const SizedBox(width: AppDimensions.spacingMD),
            _AppBarButton(
              icon: Icons.settings_rounded,
              onTap: onSettings ?? () {},
              tooltip: AppStrings.settings,
            ),
          ],
        ],
      ),
    );
  }
}

/// Tombol icon untuk AppBar — ukuran besar untuk TV
class _AppBarButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _AppBarButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  State<_AppBarButton> createState() => _AppBarButtonState();
}

class _AppBarButtonState extends State<_AppBarButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Tooltip(
          message: widget.tooltip,
          child: AnimatedContainer(
            duration: AppDimensions.animFast,
            width: AppDimensions.minTouchTarget + AppDimensions.spacingMD,
            height: AppDimensions.minTouchTarget,
            decoration: BoxDecoration(
              color: _focused
                  ? AppColors.primary.withAlpha(30)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
              border: Border.all(
                color: _focused ? AppColors.focusBorder : Colors.transparent,
                width: 2,
              ),
            ),
            child: Icon(
              widget.icon,
              color: _focused ? AppColors.secondary : AppColors.textSecondary,
              size: AppDimensions.iconMD,
            ),
          ),
        ),
      ),
    );
  }
}
