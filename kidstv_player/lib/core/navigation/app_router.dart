import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/pages/splash_screen.dart';
import '../../presentation/pages/home_screen.dart';
import '../../presentation/pages/category_detail_screen.dart';
import '../../presentation/pages/video_player_screen.dart';
import '../../presentation/pages/settings_screen.dart';

// ── Route Names ───────────────────────────────────────────────────────────────

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String home = '/home';
  static const String category = '/category/:categoryId';
  static const String player = '/player/:videoId';
  static const String settings = '/settings';

  // Helper untuk build path dengan parameter
  static String categoryPath(String categoryId) => '/category/$categoryId';
  static String playerPath(String videoId, String categoryId) =>
      '/player/$videoId?categoryId=$categoryId';
}

// ── Router Provider ───────────────────────────────────────────────────────────

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      // ── Splash ─────────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) => _buildPage(
          context,
          state,
          const SplashScreen(),
        ),
      ),

      // ── Home ───────────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) => _buildPage(
          context,
          state,
          const HomeScreen(),
        ),
      ),

      // ── Category Detail ────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.category,
        name: 'category',
        pageBuilder: (context, state) {
          final categoryId = state.pathParameters['categoryId']!;
          return _buildPage(
            context,
            state,
            CategoryDetailScreen(categoryId: categoryId),
          );
        },
      ),

      // ── Video Player ───────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.player,
        name: 'player',
        pageBuilder: (context, state) {
          final videoId = state.pathParameters['videoId']!;
          final categoryId = state.uri.queryParameters['categoryId'] ?? '';
          return _buildPage(
            context,
            state,
            VideoPlayerScreen(videoId: videoId, categoryId: categoryId),
            fullscreenDialog: true,
          );
        },
      ),

      // ── Settings ───────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        pageBuilder: (context, state) => _buildPage(
          context,
          state,
          const SettingsScreen(),
        ),
      ),
    ],

    // ── Error Handler ─────────────────────────────────────────────────────────
    errorPageBuilder: (context, state) => _buildPage(
      context,
      state,
      _ErrorPage(error: state.error.toString()),
    ),
  );
});

// ── Page Builder Helper ───────────────────────────────────────────────────────

CustomTransitionPage<void> _buildPage(
  BuildContext context,
  GoRouterState state,
  Widget child, {
  bool fullscreenDialog = false,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    fullscreenDialog: fullscreenDialog,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Fade transition — smooth untuk TV
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        ),
        child: child,
      );
    },
  );
}

// ── Error Page ────────────────────────────────────────────────────────────────

class _ErrorPage extends StatelessWidget {
  final String error;

  const _ErrorPage({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFF85149),
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Halaman tidak ditemukan',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE6EDF3),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              error,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF8B949E),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go(AppRoutes.home),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Ke Beranda'),
            ),
          ],
        ),
      ),
    );
  }
}
