import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_router.dart';
import '../../core/navigation/tv_focus_manager.dart';
import '../providers/video_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/loading_shimmer.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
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

    // Dispose nodes lama
    for (final node in _focusNodes) {
      node.dispose();
    }
    _focusNodes.clear();

    // Buat nodes baru
    for (int i = 0; i < count; i++) {
      _focusNodes.add(FocusNode());
    }

    _focusManager = TVFocusManager.homeGrid(itemCount: count);

    // Focus ke item pertama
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

  KeyEventResult _handleKeyEvent(KeyEvent event) {
    if (_focusManager == null) return KeyEventResult.ignored;

    final handled = _focusManager!.handleKeyEvent(
      event,
      _focusedIndex,
      onMoveTo: _moveFocus,
    );

    return handled ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: KidsTVAppBar(
          showSettings: true,
          onSettings: () => context.push(AppRoutes.settings),
        ),
        body: categoriesAsync.when(
          loading: () => const HomeCategoryShimmer(),
          error: (error, _) => _buildError(error.toString()),
          data: (categories) {
            _initFocusNodes(categories.length);
            return _buildGrid(categories);
          },
        ),
      ),
    );
  }

  Widget _buildGrid(List categories) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppDimensions.gridPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppDimensions.homeGridColumns,
        crossAxisSpacing: AppDimensions.gridSpacing,
        mainAxisSpacing: AppDimensions.gridSpacing,
        childAspectRatio: AppDimensions.categoryCardAspectRatio,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryCard(
          category: category,
          focusNode: index < _focusNodes.length ? _focusNodes[index] : null,
          isFocused: _focusedIndex == index,
          onTap: () => context.push(AppRoutes.categoryPath(category.id)),
        );
      },
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: AppColors.error,
            size: AppDimensions.iconXXL,
          ),
          const SizedBox(height: AppDimensions.spacingLG),
          const Text(
            AppStrings.errorLoadData,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMD),
          Text(
            message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spacingXL),
          ElevatedButton.icon(
            onPressed: () => ref.refresh(categoriesProvider),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text(AppStrings.retry),
          ),
        ],
      ),
    );
  }
}
