import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/routes/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/neon_icon_button.dart';
import '../../downloader/providers/downloader_provider.dart';
import '../../music_player/providers/music_player_provider.dart';
import '../../library/providers/library_provider.dart';
import '../../downloads/providers/downloads_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _handleQuickDownload() {
    final text = _urlController.text.trim();
    if (text.isNotEmpty) {
      ref.read(downloaderProvider.notifier).analyzeUrl(text);
      context.go(RoutePaths.downloader);
    }
  }

  @override
  Widget build(BuildContext context) {
    final downloaderState = ref.watch(downloaderProvider);
    final libraryState = ref.watch(libraryProvider);
    final downloadsState = ref.watch(downloadsProvider);
    final activeDownloads = downloaderState.activeDownloads;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Top Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                'VIBORA',
                                style: AppTypography.displaySmall.copyWith(
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary,
                                      blurRadius: 6,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      NeonIconButton(
                        icon: Icons.settings_rounded,
                        onPressed: () => context.push(RoutePaths.settings),
                        tooltip: 'Settings',
                      ),
                    ],
                  ),
                ),
              ),

              // Quick URL Downloader Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    borderColor: AppColors.primary.withOpacity(0.3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.flash_on_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Instant Video Downloader',
                              style: AppTypography.titleSmall.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: _urlController,
                          hintText: 'Paste video link (MP4, stream, etc.)...',
                          prefixIcon: Icons.link_rounded,
                          onSubmitted: (_) => _handleQuickDownload(),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _handleQuickDownload,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: const Color(0xFF001E2B),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                            icon: const Icon(Icons.search_rounded, size: 18),
                            label: Text(
                              'Analyze & Download',
                              style: AppTypography.labelLarge.copyWith(
                                color: const Color(0xFF001E2B),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Active Downloads Banner (if any)
              if (activeDownloads.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Active Downloads',
                          style: AppTypography.titleMedium,
                        ),
                        Text(
                          '${activeDownloads.length} in progress',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 110,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: activeDownloads.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final item = activeDownloads[index];
                        return SizedBox(
                          width: 260,
                          child: GlassCard(
                            padding: const EdgeInsets.all(12),
                            borderColor: AppColors.primary.withOpacity(0.4),
                            onTap: () => context.go(RoutePaths.downloader),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.title,
                                  style: AppTypography.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${Formatters.formatPercent(item.progress)} • ${Formatters.formatSpeed(item.speedBytesPerSec)}',
                                      style: AppTypography.bodySmall,
                                    ),
                                    Text(
                                      item.quality,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: item.progress,
                                    backgroundColor: AppColors.glassBorder,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          AppColors.primary,
                                        ),
                                    minHeight: 4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],

              // Core Functionalities Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'Core Features',
                    style: AppTypography.titleMedium,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.15,
                  children: [
                    _FeatureTile(
                      title: 'Video Downloader',
                      subtitle: 'Multi-resolution (1080p, 720p)',
                      icon: Icons.video_file_rounded,
                      color: AppColors.primary,
                      onTap: () => context.go(RoutePaths.downloader),
                    ),
                    _FeatureTile(
                      title: 'Audio Converter',
                      subtitle: 'MP3, AAC, WAV, FLAC',
                      icon: Icons.transform_rounded,
                      color: AppColors.accent,
                      onTap: () => context.go(RoutePaths.converter),
                    ),
                    _FeatureTile(
                      title: 'Music Player',
                      subtitle: '${libraryState.tracks.length} local tracks',
                      icon: Icons.music_note_rounded,
                      color: AppColors.accentPurple,
                      onTap: () => context.go(RoutePaths.library),
                    ),
                    _FeatureTile(
                      title: 'Media Library',
                      subtitle:
                          '${downloadsState.videos.length} videos, ${downloadsState.audios.length} audios',
                      icon: Icons.folder_special_rounded,
                      color: AppColors.secondary,
                      onTap: () => context.push(RoutePaths.downloads),
                    ),
                  ],
                ),
              ),

              // Recent / Featured Audio Library Tracks
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Music', style: AppTypography.titleMedium),
                      GestureDetector(
                        onTap: () => context.go(RoutePaths.library),
                        child: Text(
                          'View All',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= libraryState.tracks.length || index >= 4)
                      return null;
                    final track = libraryState.tracks[index];

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        onTap: () {
                          ref
                              .read(musicPlayerProvider.notifier)
                              .playTrack(
                                track,
                                playlist: libraryState.tracks,
                                index: index,
                              );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: AppColors.primaryGradient,
                              ),
                              child: const Icon(
                                Icons.music_note_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    track.title,
                                    style: AppTypography.titleSmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${track.artist} • ${Formatters.formatDuration(track.duration)}',
                                    style: AppTypography.bodySmall,
                                    maxLines: 1,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.play_circle_fill_rounded,
                                color: AppColors.primary,
                                size: 30,
                              ),
                              onPressed: () {
                                ref
                                    .read(musicPlayerProvider.notifier)
                                    .playTrack(
                                      track,
                                      playlist: libraryState.tracks,
                                      index: index,
                                    );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: libraryState.tracks.length > 4
                      ? 4
                      : libraryState.tracks.length,
                ),
              ),

              // Bottom padding to clear floating navigation bar
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: color.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
