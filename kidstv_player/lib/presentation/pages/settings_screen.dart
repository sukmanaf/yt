import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../providers/settings_provider.dart';
import '../providers/watch_history_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/focusable_widget.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final List<FocusNode> _focusNodes = List.generate(5, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focusNodes.isNotEmpty) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(AppStrings.settingsClearHistory),
          content: const Text(AppStrings.settingsClearHistoryConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                ref.read(watchHistoryProvider.notifier).clearAll();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(AppStrings.settingsHistoryCleared),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text(AppStrings.confirm),
            ),
          ],
        );
      },
    );
  }

  void _showClearCacheDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(AppStrings.settingsCacheCleared),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: KidsTVAppBar(
        title: AppStrings.settingsTitle,
        showBack: true,
        onBack: () => context.pop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.gridPadding,
          vertical: AppDimensions.spacingLG,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Playback & General
            const Text(
              'Pengaturan Umum',
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMD),

            // 1. Auto Play Next Episode
            FocusableWidget(
              focusNode: _focusNodes[0],
              onEnter: () {
                settingsNotifier.setAutoPlayNext(value: !settings.autoPlayNext);
              },
              child: ListTile(
                leading: const Icon(Icons.playlist_play_rounded,
                    size: 32, color: AppColors.primary),
                title: const Text(AppStrings.settingsAutoPlay,
                    style: AppTextStyles.settingTitle),
                subtitle: const Text(AppStrings.settingsAutoPlayDesc,
                    style: AppTextStyles.settingDesc),
                trailing: Switch(
                  value: settings.autoPlayNext,
                  onChanged: (val) =>
                      settingsNotifier.setAutoPlayNext(value: val),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingSM),

            // 2. Video Quality
            FocusableWidget(
              focusNode: _focusNodes[1],
              onEnter: () {
                final nextQuality = settings.defaultQuality == 'auto'
                    ? '720p'
                    : settings.defaultQuality == '720p'
                        ? '480p'
                        : 'auto';
                settingsNotifier.setQuality(nextQuality);
              },
              child: ListTile(
                leading: const Icon(Icons.high_quality_rounded,
                    size: 32, color: AppColors.primary),
                title: const Text(AppStrings.settingsQuality,
                    style: AppTextStyles.settingTitle),
                subtitle: Text(
                  settings.defaultQuality == 'auto'
                      ? AppStrings.settingsQualityAuto
                      : settings.defaultQuality == '720p'
                          ? AppStrings.settingsQuality720p
                          : AppStrings.settingsQuality480p,
                  style: AppTextStyles.settingDesc,
                ),
                trailing: const Icon(Icons.swap_horiz_rounded,
                    color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingSM),

            // 3. Language
            FocusableWidget(
              focusNode: _focusNodes[2],
              onEnter: () {
                final nextLang = settings.language == 'id' ? 'en' : 'id';
                settingsNotifier.setLanguage(nextLang);
              },
              child: ListTile(
                leading: const Icon(Icons.language_rounded,
                    size: 32, color: AppColors.primary),
                title: const Text(AppStrings.settingsLanguage,
                    style: AppTextStyles.settingTitle),
                subtitle: Text(
                  settings.language == 'id'
                      ? AppStrings.settingsLanguageId
                      : AppStrings.settingsLanguageEn,
                  style: AppTextStyles.settingDesc,
                ),
                trailing: const Icon(Icons.swap_horiz_rounded,
                    color: AppColors.textSecondary),
              ),
            ),

            const SizedBox(height: AppDimensions.spacingXL),
            const Divider(),
            const SizedBox(height: AppDimensions.spacingLG),

            // Section 2: Storage & Maintenance
            const Text(
              'Penyimpanan & Data',
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMD),

            // 4. Clear Watch History
            FocusableWidget(
              focusNode: _focusNodes[3],
              onEnter: _showClearHistoryDialog,
              child: const ListTile(
                leading: Icon(Icons.history_toggle_off_rounded,
                    size: 32, color: AppColors.warning),
                title: Text(AppStrings.settingsClearHistory,
                    style: AppTextStyles.settingTitle),
                subtitle: Text(AppStrings.settingsClearHistoryDesc,
                    style: AppTextStyles.settingDesc),
                trailing:
                    Icon(Icons.delete_outline_rounded, color: AppColors.error),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingSM),

            // 5. Clear Cache
            FocusableWidget(
              focusNode: _focusNodes[4],
              onEnter: _showClearCacheDialog,
              child: const ListTile(
                leading: Icon(Icons.cleaning_services_rounded,
                    size: 32, color: AppColors.primary),
                title: Text(AppStrings.settingsClearCache,
                    style: AppTextStyles.settingTitle),
                subtitle: Text(AppStrings.settingsClearCacheDesc,
                    style: AppTextStyles.settingDesc),
                trailing:
                    Icon(Icons.cached_rounded, color: AppColors.textSecondary),
              ),
            ),

            const SizedBox(height: AppDimensions.spacingXL),
            const Divider(),
            const SizedBox(height: AppDimensions.spacingLG),

            // Section 3: About App
            const Center(
              child: Column(
                children: [
                  Text(
                    '${AppStrings.appName} ${AppStrings.appVersion}',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 16),
                  ),
                  SizedBox(height: 4),
                  Text(
                    AppStrings.aboutDesc,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                    textAlign: TextAlign.center,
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
