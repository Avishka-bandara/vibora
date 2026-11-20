import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/glass_container.dart';
import '../../../shared/widgets/neon_icon_button.dart';
import '../providers/music_player_provider.dart';
import '../services/audio_player_service.dart';

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );

    final isPlaying = ref.read(musicPlayerProvider).isPlaying;
    if (isPlaying) {
      _rotationController.repeat();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  void _showQueueBottomSheet() {
    final state = ref.read(musicPlayerProvider);
    final notifier = ref.read(musicPlayerProvider.notifier);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Playback Queue', style: AppTypography.titleLarge),
                  Text('${state.playlist.length} tracks', style: AppTypography.bodySmall),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: state.playlist.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final track = state.playlist[index];
                    final isCurrent = track.id == state.currentTrack?.id;

                    return ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      tileColor: isCurrent ? AppColors.primary.withOpacity(0.15) : Colors.transparent,
                      leading: Icon(
                        isCurrent ? Icons.equalizer_rounded : Icons.music_note_rounded,
                        color: isCurrent ? AppColors.primary : AppColors.textMuted,
                      ),
                      title: Text(
                        track.title,
                        style: TextStyle(
                          color: isCurrent ? AppColors.primary : AppColors.textPrimary,
                          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(track.artist, style: AppTypography.bodySmall, maxLines: 1),
                      trailing: Text(Formatters.formatDuration(track.duration), style: AppTypography.bodySmall),
                      onTap: () {
                        notifier.playTrack(track, playlist: state.playlist, index: index);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSpeedPicker() {
    final state = ref.read(musicPlayerProvider);
    final notifier = ref.read(musicPlayerProvider.notifier);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Playback Speed', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AppConstants.playbackSpeeds.map((speed) {
                  final isSelected = (state.speed - speed).abs() < 0.05;
                  return ChoiceChip(
                    label: Text('${speed}x'),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    backgroundColor: AppColors.glassSurface,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.glassBorder,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    onSelected: (_) {
                      notifier.setSpeed(speed);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(musicPlayerProvider);
    final notifier = ref.read(musicPlayerProvider.notifier);
    final track = state.currentTrack;

    // Sync rotation animation
    if (state.isPlaying) {
      if (!_rotationController.isAnimating) _rotationController.repeat();
    } else {
      if (_rotationController.isAnimating) _rotationController.stop();
    }

    if (track == null) {
      return Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: const Center(child: Text('No track is currently playing')),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final discSize = screenWidth * 0.72;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              children: [
                // Top App Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    NeonIconButton(
                      icon: Icons.keyboard_arrow_down_rounded,
                      size: 42,
                      iconSize: 26,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Column(
                      children: [
                        Text(
                          'NOW PLAYING',
                          style: AppTypography.labelSmall.copyWith(
                            letterSpacing: 2,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          track.album,
                          style: AppTypography.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    NeonIconButton(
                      icon: Icons.queue_music_rounded,
                      size: 42,
                      iconSize: 22,
                      onPressed: _showQueueBottomSheet,
                    ),
                  ],
                ),

                const Spacer(flex: 1),

                // Large Animated Album Artwork Disc
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Ambient Glow
                      Container(
                        width: discSize + 30,
                        height: discSize + 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(state.isPlaying ? 0.35 : 0.15),
                              blurRadius: 40,
                              spreadRadius: 6,
                            ),
                          ],
                        ),
                      ),

                      // Vinyl Disc with Rotation
                      RotationTransition(
                        turns: _rotationController,
                        child: Container(
                          width: discSize,
                          height: discSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [
                                Color(0xFF1E293B),
                                Color(0xFF0F172A),
                                Color(0xFF090D16),
                              ],
                              stops: [0.3, 0.7, 1.0],
                            ),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.4),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: discSize * 0.45,
                              height: discSize * 0.45,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.primaryGradient,
                                border: Border.all(color: Colors.white.withOpacity(0.4), width: 3),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.music_note_rounded,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 1),

                // Song Title, Artist & Favorite Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.title,
                            style: AppTypography.titleLarge.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            track.artist,
                            style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        track.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: track.isFavorite ? AppColors.error : AppColors.textSecondary,
                        size: 28,
                      ),
                      onPressed: () => notifier.toggleFavorite(track),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share_rounded, color: AppColors.textSecondary, size: 24),
                      onPressed: () => Share.shareXFiles([XFile(track.filePath)], text: track.title),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Seek Bar Slider & Timers
                Column(
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: AppColors.glassBorder,
                        thumbColor: Colors.white,
                      ),
                      child: Slider(
                        value: state.position.inMilliseconds
                            .toDouble()
                            .clamp(0.0, state.duration.inMilliseconds.toDouble()),
                        max: state.duration.inMilliseconds.toDouble() > 0
                            ? state.duration.inMilliseconds.toDouble()
                            : 1.0,
                        onChanged: (val) {
                          notifier.seek(Duration(milliseconds: val.toInt()));
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            Formatters.formatDuration(state.position),
                            style: AppTypography.bodySmall,
                          ),
                          Text(
                            Formatters.formatDuration(state.duration),
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Playback Controls Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Shuffle
                    IconButton(
                      icon: Icon(
                        Icons.shuffle_rounded,
                        color: state.isShuffle ? AppColors.primary : AppColors.textMuted,
                        size: 24,
                      ),
                      onPressed: () => notifier.toggleShuffle(),
                    ),
                    // Skip Backward
                    IconButton(
                      icon: const Icon(Icons.replay_10_rounded, color: AppColors.textPrimary, size: 28),
                      onPressed: () => notifier.seekBackward(10),
                    ),
                    // Previous Track
                    IconButton(
                      icon: const Icon(Icons.skip_previous_rounded, color: AppColors.textPrimary, size: 36),
                      onPressed: () => notifier.previous(),
                    ),
                    // Central 3D Play/Pause Button
                    GestureDetector(
                      onTap: () => notifier.playPause(),
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.45),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: const Color(0xFF001E2B),
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                    // Next Track
                    IconButton(
                      icon: const Icon(Icons.skip_next_rounded, color: AppColors.textPrimary, size: 36),
                      onPressed: () => notifier.next(),
                    ),
                    // Skip Forward
                    IconButton(
                      icon: const Icon(Icons.forward_10_rounded, color: AppColors.textPrimary, size: 28),
                      onPressed: () => notifier.seekForward(10),
                    ),
                    // Repeat
                    IconButton(
                      icon: Icon(
                        state.repeatMode == PlayerRepeatMode.one
                            ? Icons.repeat_one_rounded
                            : Icons.repeat_rounded,
                        color: state.repeatMode != PlayerRepeatMode.off
                            ? AppColors.primary
                            : AppColors.textMuted,
                        size: 24,
                      ),
                      onPressed: () => notifier.toggleRepeat(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Speed Selector Pill
                Center(
                  child: GestureDetector(
                    onTap: _showSpeedPicker,
                    child: GlassContainer(
                      borderRadius: 14,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.speed_rounded, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(
                            'Speed: ${state.speed}x',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
