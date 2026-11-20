import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/routes/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/status_badge.dart';
import '../providers/downloads_provider.dart';
import '../../music_player/providers/music_player_provider.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSortDialog() {
    final state = ref.read(downloadsProvider);
    final notifier = ref.read(downloadsProvider.notifier);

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
              Text('Sort Media', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              ListTile(
                title: const Text('Date (Newest First)'),
                trailing: state.sortOrder == MediaSortOrder.dateDesc
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  notifier.setSortOrder(MediaSortOrder.dateDesc);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Date (Oldest First)'),
                trailing: state.sortOrder == MediaSortOrder.dateAsc
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  notifier.setSortOrder(MediaSortOrder.dateAsc);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('File Size (Largest First)'),
                trailing: state.sortOrder == MediaSortOrder.sizeDesc
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  notifier.setSortOrder(MediaSortOrder.sizeDesc);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Name (A-Z)'),
                trailing: state.sortOrder == MediaSortOrder.nameAsc
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  notifier.setSortOrder(MediaSortOrder.nameAsc);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(downloadsProvider);
    final notifier = ref.read(downloadsProvider.notifier);
    final isVideosTab = state.currentCategory == MediaCategory.videos;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Downloaded Media',
        subtitle: isVideosTab
            ? '${state.videos.length} videos • ${Formatters.formatBytes(state.totalVideoBytes)}'
            : '${state.audios.length} tracks • ${Formatters.formatBytes(state.totalAudioBytes)}',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded, color: AppColors.textPrimary),
            onPressed: _showSortDialog,
            tooltip: 'Sort Options',
          ),
        ],
      ),
      body: GradientBackground(
        child: Column(
          children: [
            // Category Selector Tabs (Videos & Audio)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.glassSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _CategoryPill(
                        label: 'Videos (${state.videos.length})',
                        icon: Icons.video_library_rounded,
                        isSelected: isVideosTab,
                        onTap: () => notifier.setCategory(MediaCategory.videos),
                      ),
                    ),
                    Expanded(
                      child: _CategoryPill(
                        label: 'Audio (${state.audios.length})',
                        icon: Icons.audio_file_rounded,
                        isSelected: !isVideosTab,
                        onTap: () => notifier.setCategory(MediaCategory.audio),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: AppTextField(
                controller: _searchController,
                hintText: isVideosTab ? 'Search downloaded videos...' : 'Search downloaded audio...',
                prefixIcon: Icons.search_rounded,
                showPasteAction: false,
                onChanged: (val) => notifier.setSearchQuery(val),
                onClear: () => notifier.setSearchQuery(''),
              ),
            ),

            // Content List
            Expanded(
              child: isVideosTab
                  ? _buildVideosList(state, notifier)
                  : _buildAudioList(state, notifier),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideosList(DownloadsState state, DownloadsNotifier notifier) {
    final list = state.filteredVideos;
    if (list.isEmpty) {
      return EmptyStateView(
        icon: Icons.video_file_outlined,
        title: 'No downloaded videos',
        message: state.searchQuery.isNotEmpty
            ? 'No downloaded videos match your search.'
            : 'Videos you download will appear here.',
        actionLabel: 'Go to Downloader',
        onAction: () => context.go(RoutePaths.downloader),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final video = list[index];

        return GlassCard(
          padding: const EdgeInsets.all(12),
          onTap: () {
            context.push(
              RoutePaths.videoPlayer,
              extra: {'filePath': video.filePath, 'title': video.title},
            );
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Thumbnail placeholder / video icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: AppColors.accentGradient,
                ),
                child: const Center(
                  child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      style: AppTypography.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        StatusBadge(label: video.quality, type: BadgeType.primary),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.formatBytes(video.fileSize),
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Added ${Formatters.formatDate(video.createdAt)}',
                      style: AppTypography.bodySmall.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, color: AppColors.textMuted),
                color: AppColors.surfaceElevated,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'play',
                    child: Row(
                      children: [
                        Icon(Icons.play_circle_fill_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Play Video'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'convert',
                    child: Row(
                      children: [
                        Icon(Icons.transform_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Convert to Audio'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Share'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
                onSelected: (action) {
                  if (action == 'play') {
                    context.push(
                      RoutePaths.videoPlayer,
                      extra: {'filePath': video.filePath, 'title': video.title},
                    );
                  } else if (action == 'convert') {
                    context.go(RoutePaths.converter);
                  } else if (action == 'share') {
                    Share.shareXFiles([XFile(video.filePath)], text: video.title);
                  } else if (action == 'delete') {
                    notifier.deleteVideo(video);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAudioList(DownloadsState state, DownloadsNotifier notifier) {
    final list = state.filteredAudios;
    if (list.isEmpty) {
      return EmptyStateView(
        icon: Icons.music_off_outlined,
        title: 'No audio files',
        message: state.searchQuery.isNotEmpty
            ? 'No audio files match your search.'
            : 'Audio files extracted or added will appear here.',
        actionLabel: 'Convert a Video',
        onAction: () => context.go(RoutePaths.converter),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final audio = list[index];

        return GlassCard(
          padding: const EdgeInsets.all(12),
          onTap: () {
            ref.read(musicPlayerProvider.notifier).playTrack(audio, playlist: list, index: index);
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: AppColors.primaryGradient,
                ),
                child: const Center(
                  child: Icon(Icons.music_note_rounded, color: Colors.white, size: 26),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      audio.title,
                      style: AppTypography.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${audio.artist} • ${Formatters.formatDuration(audio.duration)} • ${Formatters.formatBytes(audio.fileSize)}',
                      style: AppTypography.bodySmall,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  audio.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: audio.isFavorite ? AppColors.error : AppColors.textMuted,
                  size: 20,
                ),
                onPressed: () => notifier.toggleAudioFavorite(audio),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, color: AppColors.textMuted),
                color: AppColors.surfaceElevated,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'play',
                    child: Row(
                      children: [
                        Icon(Icons.play_arrow_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Play Now'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Share'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
                onSelected: (action) {
                  if (action == 'play') {
                    ref.read(musicPlayerProvider.notifier).playTrack(audio, playlist: list, index: index);
                  } else if (action == 'share') {
                    Share.shareXFiles([XFile(audio.filePath)], text: audio.title);
                  } else if (action == 'delete') {
                    notifier.deleteAudio(audio);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? const Color(0xFF001E2B) : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? const Color(0xFF001E2B) : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
