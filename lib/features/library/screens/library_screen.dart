import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../providers/library_provider.dart';
import '../../music_player/providers/music_player_provider.dart';
import '../../music_player/models/audio_track.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSortDialog() {
    final state = ref.read(libraryProvider);
    final notifier = ref.read(libraryProvider.notifier);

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
              Text('Sort Music By', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              ListTile(
                title: const Text('Date Added'),
                trailing: state.sortBy == LibrarySort.dateAdded
                    ? Icon(state.isAscending ? Icons.arrow_upward : Icons.arrow_downward, color: AppColors.primary)
                    : null,
                onTap: () {
                  notifier.setSort(LibrarySort.dateAdded);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Title (A-Z)'),
                trailing: state.sortBy == LibrarySort.title
                    ? Icon(state.isAscending ? Icons.arrow_upward : Icons.arrow_downward, color: AppColors.primary)
                    : null,
                onTap: () {
                  notifier.setSort(LibrarySort.title);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Artist'),
                trailing: state.sortBy == LibrarySort.artist
                    ? Icon(state.isAscending ? Icons.arrow_upward : Icons.arrow_downward, color: AppColors.primary)
                    : null,
                onTap: () {
                  notifier.setSort(LibrarySort.artist);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Duration'),
                trailing: state.sortBy == LibrarySort.duration
                    ? Icon(state.isAscending ? Icons.arrow_upward : Icons.arrow_downward, color: AppColors.primary)
                    : null,
                onTap: () {
                  notifier.setSort(LibrarySort.duration);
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
    final state = ref.watch(libraryProvider);
    final notifier = ref.read(libraryProvider.notifier);
    final filteredTracks = state.filteredTracks;
    final playerState = ref.watch(musicPlayerProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Music Library',
        subtitle: '${state.tracks.length} tracks available',
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded, color: AppColors.textPrimary),
            onPressed: _showSortDialog,
            tooltip: 'Sort Music',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textPrimary),
            onPressed: () => notifier.scanTracks(),
            tooltip: 'Rescan Device',
          ),
        ],
      ),
      body: GradientBackground(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: AppTextField(
                controller: _searchController,
                hintText: 'Search songs, artists, albums...',
                prefixIcon: Icons.search_rounded,
                showPasteAction: false,
                onChanged: (val) => notifier.setSearchQuery(val),
                onClear: () => notifier.setSearchQuery(''),
              ),
            ),

            // Tab Filter Bar: Songs, Favorites, Albums, Artists
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  _TabPill(
                    label: 'All Songs',
                    count: state.tracks.length,
                    isSelected: state.currentTab == LibraryTab.songs,
                    onTap: () => notifier.setTab(LibraryTab.songs),
                  ),
                  const SizedBox(width: 8),
                  _TabPill(
                    label: 'Favorites',
                    count: state.tracks.where((t) => t.isFavorite).length,
                    isSelected: state.currentTab == LibraryTab.favorites,
                    onTap: () => notifier.setTab(LibraryTab.favorites),
                  ),
                  const SizedBox(width: 8),
                  _TabPill(
                    label: 'Albums',
                    count: state.albums.keys.length,
                    isSelected: state.currentTab == LibraryTab.albums,
                    onTap: () => notifier.setTab(LibraryTab.albums),
                  ),
                  const SizedBox(width: 8),
                  _TabPill(
                    label: 'Artists',
                    count: state.artists.keys.length,
                    isSelected: state.currentTab == LibraryTab.artists,
                    onTap: () => notifier.setTab(LibraryTab.artists),
                  ),
                ],
              ),
            ),

            // Track list or Groups
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredTracks.isEmpty
                      ? EmptyStateView(
                          icon: Icons.music_off_rounded,
                          title: 'No tracks found',
                          message: state.searchQuery.isNotEmpty
                              ? 'No songs match your search query.'
                              : 'No music files detected on this device yet.',
                          actionLabel: 'Scan for Music',
                          onAction: () => notifier.scanTracks(),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 140),
                          itemCount: filteredTracks.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final track = filteredTracks[index];
                            final isPlaying =
                                playerState.currentTrack?.id == track.id && playerState.isPlaying;

                            return GlassCard(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              borderColor: isPlaying
                                  ? AppColors.primary.withOpacity(0.5)
                                  : AppColors.glassBorder,
                              onTap: () {
                                ref.read(musicPlayerProvider.notifier).playTrack(
                                      track,
                                      playlist: filteredTracks,
                                      index: index,
                                    );
                              },
                              child: Row(
                                children: [
                                  // Artwork or dynamic gradient disc
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: isPlaying
                                          ? AppColors.primaryGradient
                                          : AppColors.glassGradient,
                                    ),
                                    child: Center(
                                      child: Icon(
                                        isPlaying ? Icons.equalizer_rounded : Icons.music_note_rounded,
                                        color: isPlaying ? Colors.white : AppColors.primary,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          track.title,
                                          style: AppTypography.titleSmall.copyWith(
                                            color: isPlaying ? AppColors.primary : AppColors.textPrimary,
                                            fontWeight: isPlaying ? FontWeight.w700 : FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${track.artist} • ${Formatters.formatDuration(track.duration)} • ${track.format}',
                                          style: AppTypography.bodySmall,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      track.isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color: track.isFavorite ? AppColors.error : AppColors.textMuted,
                                      size: 20,
                                    ),
                                    onPressed: () => notifier.toggleFavorite(track),
                                  ),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert_rounded,
                                        color: AppColors.textMuted, size: 20),
                                    color: AppColors.surfaceElevated,
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'play_next',
                                        child: Row(
                                          children: [
                                            Icon(Icons.playlist_play_rounded, size: 18),
                                            SizedBox(width: 8),
                                            Text('Play Next'),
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
                                            Icon(Icons.delete_outline_rounded,
                                                size: 18, color: AppColors.error),
                                            SizedBox(width: 8),
                                            Text('Delete', style: TextStyle(color: AppColors.error)),
                                          ],
                                        ),
                                      ),
                                    ],
                                    onSelected: (action) {
                                      if (action == 'share') {
                                        Share.shareXFiles([XFile(track.filePath)], text: track.title);
                                      } else if (action == 'delete') {
                                        notifier.deleteTrack(track.id);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.18) : AppColors.glassSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary.withOpacity(0.4) : AppColors.glassBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary.withOpacity(0.3) : AppColors.glassBorder,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
