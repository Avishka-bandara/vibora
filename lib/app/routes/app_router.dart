import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';
import 'route_paths.dart';
import 'main_shell.dart';
import '../../features/home/screens/splash_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/downloader/screens/downloader_screen.dart';
import '../../features/converter/screens/converter_screen.dart';
import '../../features/library/screens/library_screen.dart';
import '../../features/music_player/screens/now_playing_screen.dart';
import '../../features/downloads/screens/downloads_screen.dart';
import '../../features/downloads/screens/video_player_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    routes: [
      // Splash Screen
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // Stateful Shell with Persistent Bottom Navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                name: RouteNames.home,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: HomeScreen(),
                ),
              ),
            ],
          ),

          // Branch 1: Video Downloader
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.downloader,
                name: RouteNames.downloader,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: DownloaderScreen(),
                ),
              ),
            ],
          ),

          // Branch 2: Video-to-Audio Converter
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.converter,
                name: RouteNames.converter,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: ConverterScreen(),
                ),
              ),
            ],
          ),

          // Branch 3: Music Library
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.library,
                name: RouteNames.library,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: LibraryScreen(),
                ),
              ),
            ],
          ),
        ],
      ),

      // Immersive Now Playing Full Screen Route
      GoRoute(
        path: RoutePaths.nowPlaying,
        name: RouteNames.nowPlaying,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const NowPlayingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            );
          },
        ),
      ),

      // Downloaded Media Library Route
      GoRoute(
        path: RoutePaths.downloads,
        name: RouteNames.downloads,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DownloadsScreen(),
      ),

      // Video Player Route
      GoRoute(
        path: RoutePaths.videoPlayer,
        name: RouteNames.videoPlayer,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final filePath = extra['filePath'] as String? ?? '';
          final title = extra['title'] as String? ?? 'Video Player';
          return VideoPlayerScreen(filePath: filePath, title: title);
        },
      ),

      // Settings Route
      GoRoute(
        path: RoutePaths.settings,
        name: RouteNames.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
