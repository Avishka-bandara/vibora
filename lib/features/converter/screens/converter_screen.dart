import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/glass_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../providers/converter_provider.dart';
import '../models/conversion_item.dart';
import '../../downloader/providers/downloader_provider.dart';
import '../../music_player/providers/music_player_provider.dart';
import '../../music_player/models/audio_track.dart';

class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pickVideoFromDevice() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null) {
          ref.read(converterProvider.notifier).selectVideo(
                path: file.path!,
                title: file.name,
                size: file.size,
              );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick video: $e')),
      );
    }
  }

  void _showDownloadedVideosPicker() {
    final downloads = ref.read(downloaderProvider).completedDownloads;
    if (downloads.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No downloaded videos found. Download a video first!')),
      );
      return;
    }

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
              Text('Select Downloaded Video', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: downloads.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final d = downloads[index];
                    return GlassCard(
                      padding: const EdgeInsets.all(12),
                      onTap: () {
                        ref.read(converterProvider.notifier).selectVideo(
                              path: d.filePath,
                              title: d.title,
                              size: d.fileSize,
                            );
                        Navigator.pop(context);
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.video_file_rounded, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.title, style: AppTypography.titleSmall, maxLines: 1),
                                Text(
                                  '${d.quality} • ${Formatters.formatBytes(d.fileSize)}',
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(converterProvider);
    final notifier = ref.read(converterProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Video to Audio',
        subtitle: 'Extract MP3, AAC, M4A, WAV & FLAC',
      ),
      body: GradientBackground(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Video Source Selector
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('1. Choose Video Source', style: AppTypography.titleMedium),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: GlassButton(
                              label: 'Pick Video File',
                              icon: Icons.folder_open_rounded,
                              onPressed: _pickVideoFromDevice,
                              isPrimary: false,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlassButton(
                              label: 'From Downloads',
                              icon: Icons.download_done_rounded,
                              onPressed: _showDownloadedVideosPicker,
                              isPrimary: false,
                            ),
                          ),
                        ],
                      ),
                      if (state.hasSelectedVideo) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.movie_creation_rounded, color: AppColors.primary, size: 24),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.selectedVideoTitle ?? 'Selected Video',
                                      style: AppTypography.titleSmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (state.selectedVideoSize != null) ...[
                                      Text(
                                        Formatters.formatBytes(state.selectedVideoSize!),
                                        style: AppTypography.bodySmall,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                                onPressed: () => notifier.clearSelectedVideo(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Format & Bitrate Configuration
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('2. Output Format', style: AppTypography.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: AppConstants.supportedAudioFormats.map((fmt) {
                          final isSelected = state.selectedFormat == fmt;
                          return ChoiceChip(
                            label: Text(fmt),
                            selected: isSelected,
                            selectedColor: AppColors.primary.withOpacity(0.2),
                            backgroundColor: AppColors.glassSurface,
                            side: BorderSide(
                              color: isSelected ? AppColors.primary : AppColors.glassBorder,
                            ),
                            labelStyle: TextStyle(
                              color: isSelected ? AppColors.primary : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                            onSelected: (_) => notifier.setFormat(fmt),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      Text('3. Audio Bitrate / Quality', style: AppTypography.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: AppConstants.mp3Bitrates.map((bitrate) {
                          final isSelected = state.selectedBitrate == bitrate;
                          final isLossless = state.selectedFormat == 'WAV' || state.selectedFormat == 'FLAC';
                          final label = isLossless && bitrate == 320 ? 'Lossless (Highest)' : '$bitrate kbps';

                          return ChoiceChip(
                            label: Text(label),
                            selected: isSelected,
                            selectedColor: AppColors.secondary.withOpacity(0.2),
                            backgroundColor: AppColors.glassSurface,
                            side: BorderSide(
                              color: isSelected ? AppColors.secondary : AppColors.glassBorder,
                            ),
                            labelStyle: TextStyle(
                              color: isSelected ? AppColors.secondary : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                            onSelected: (_) => notifier.setBitrate(bitrate),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: GlassButton(
                          label: state.isConverting
                              ? 'Converting...'
                              : 'Convert to ${state.selectedFormat} (${state.selectedBitrate} kbps)',
                          icon: Icons.transform_rounded,
                          isLoading: state.isConverting,
                          onPressed: state.isConverting || !state.hasSelectedVideo
                              ? null
                              : () => notifier.startConversion(),
                          isPrimary: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Conversion History Header
            if (state.history.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text('Conversion History', style: AppTypography.titleMedium),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = state.history[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      child: _ConversionHistoryCard(
                        item: item,
                        onPlay: () {
                          final track = AudioTrack(
                            id: item.id,
                            title: item.sourceTitle,
                            artist: 'Extracted Audio',
                            album: 'Vibora Converter',
                            filePath: item.targetFilePath,
                            duration: Duration(seconds: item.durationSeconds ?? 210),
                            fileSize: item.fileSize ?? 1024 * 1024 * 3,
                            dateAdded: item.createdAt,
                            format: item.outputFormat,
                          );
                          ref.read(musicPlayerProvider.notifier).playTrack(track);
                        },
                      ),
                    );
                  },
                  childCount: state.history.length,
                ),
              ),
            ],

            const SliverToBoxAdapter(
              child: SizedBox(height: 120),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversionHistoryCard extends StatelessWidget {
  final ConversionItem item;
  final VoidCallback onPlay;

  const _ConversionHistoryCard({
    required this.item,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.accent.withOpacity(0.18),
                ),
                child: const Icon(Icons.audiotrack_rounded, color: AppColors.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.sourceTitle,
                      style: AppTypography.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${item.outputFormat} • ${item.bitrate} kbps ${item.fileSize != null ? '• ${Formatters.formatBytes(item.fileSize!)}' : ''}',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              _buildBadge(),
            ],
          ),
          if (item.status == ConversionStatus.converting) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: item.progress,
                backgroundColor: AppColors.glassBorder,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                minHeight: 3,
              ),
            ),
          ],
          if (item.status == ConversionStatus.completed) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onPlay,
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Play Audio'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadge() {
    switch (item.status) {
      case ConversionStatus.converting:
        return StatusBadge(
          label: '${Formatters.formatPercent(item.progress)} Converting',
          type: BadgeType.primary,
        );
      case ConversionStatus.completed:
        return const StatusBadge(label: 'Ready', type: BadgeType.success);
      case ConversionStatus.failed:
        return const StatusBadge(label: 'Failed', type: BadgeType.error);
      case ConversionStatus.pending:
        return const StatusBadge(label: 'Queued', type: BadgeType.neutral);
    }
  }
}
