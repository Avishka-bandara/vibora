import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/floating_bottom_bar.dart';
import '../../features/music_player/widgets/mini_player_bar.dart';
import '../../features/music_player/providers/music_player_provider.dart';
import 'route_paths.dart';

class MainShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({
    super.key,
    required this.navigationShell,
  });

  void _onItemSelected(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerNotifier = ref.read(musicPlayerProvider.notifier);

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Frosted glass Mini Player Bar (visible when a song is playing)
          const MiniPlayerBar(),
          // Custom Floating Bottom Navigation with 3D Center Music Button
          FloatingBottomBar(
            selectedIndex: navigationShell.currentIndex,
            onItemSelected: (index) => _onItemSelected(context, index),
            onCenterButtonTap: () {
              playerNotifier.playPause();
            },
            onCenterButtonLongPress: () {
              context.push(RoutePaths.nowPlaying);
            },
          ),
        ],
      ),
    );
  }
}
