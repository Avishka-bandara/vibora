import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/routes/route_paths.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/glass_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/download_item.dart';
import '../models/video_stream_info.dart';
import '../providers/downloader_provider.dart';

class DownloaderScreen extends ConsumerStatefulWidget {
  const DownloaderScreen({super.key});

  @override
  ConsumerState<DownloaderScreen> createState() => _DownloaderScreenState();
}

class _DownloaderScreenState extends ConsumerState<DownloaderScreen> {
  final TextEditingController _urlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-populate if provider has URL
    final currentUrl = ref.read(downloaderProvider).url;
    if (currentUrl.isNotEmpty) {
      _urlController.text = currentUrl;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _handleAnalyze() {
    final text = _urlController.text.trim();
    if (text.isNotEmpty) {
      ref.read(downloaderProvider.notifier).analyzeUrl(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(downloaderProvider);
    final notifier = ref.read(downloaderProvider.notifier);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Video Downloader',
        subtitle: 'Download in 1080p, 720p, 480p & 360p',
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_special_rounded, color: AppColors.textSecondary),
            onPressed: () => context.push(RoutePaths.downloads),
            tooltip: 'Downloaded Files',
          ),
        ],
      ),
      body: GradientBackground(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // URL Input Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      controller: _urlController,
                      hintText: 'Enter or paste video URL...',
                      prefixIcon: Icons.link_rounded,
                      onChanged: (val) => notifier.setUrl(val),
                      onClear: () => notifier.clearUrl(),
                      onSubmitted: (_) => _handleAnalyze(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GlassButton(
                            label: 'Analyze Video',
                            icon: Icons.search_rounded,
                            isLoading: state.isAnalyzing,
                            onPressed: state.isAnalyzing ? null : _handleAnalyze,
                            isPrimary: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Error Notice
            if (state.hasError) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: GlassCard(
                    color: AppColors.error.withOpacity(0.12),
                    borderColor: AppColors.error.withOpacity(0.35),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            // Video Analysis Result Card
            if (state.hasInfo) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: _VideoDetailsCard(
                    videoInfo: state.videoInfo!,
                    selectedFormat: state.selectedFormat,
                    onSelectFormat: (format) => notifier.selectFormat(format),
                    onStartDownload: () {
                      notifier.startDownload();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Download started! Track progress below.')),
                      );
                    },
                  ),
                ),
              ),
            ],

            // Active & Completed Downloads Header
            if (state.downloads.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'Downloads (${state.downloads.length})',
                    style: AppTypography.titleMedium,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = state.downloads[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      child: _DownloadItemCard(
                        item: item,
                        onPause: () => notifier.pauseDownload(item),
                        onResume: () => notifier.resumeDownload(item),
                        onCancel: () => notifier.cancelDownload(item),
                        onPlay: () {
                          context.push(
                            RoutePaths.videoPlayer,
                            extra: {'filePath': item.filePath, 'title': item.title},
                          );
                        },
                      ),
                    );
                  },
                  childCount: state.downloads.length,
                ),
              ),
            ],

            // Compliance & DRM Notice
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined, size: 20, color: AppColors.textMuted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppConstants.copyrightNotice,
                          style: AppTypography.bodySmall.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 120),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoDetailsCard extends StatelessWidget {
  final VideoMediaInfo videoInfo;
  final VideoFormatOption? selectedFormat;
  final ValueChanged<VideoFormatOption> onSelectFormat;
  final VoidCallback onStartDownload;

  const _VideoDetailsCard({
    required this.videoInfo,
    required this.selectedFormat,
    required this.onSelectFormat,
    required this.onStartDownload,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: AppColors.primary.withOpacity(0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: AppColors.accentGradient,
                ),
                child: const Center(
                  child: Icon(Icons.video_library_rounded, color: Colors.white, size: 36),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      videoInfo.title,
                      style: AppTypography.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Source: ${videoInfo.author ?? 'Direct stream'}',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.primary),
                    ),
                    if (videoInfo.duration != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Est. Duration: ${Formatters.formatDuration(videoInfo.duration)}',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Select Video Resolution:',
            style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: videoInfo.availableFormats.map((format) {
              final isSelected = selectedFormat?.resolution == format.resolution;
              final sizeStr = format.estimatedSizeBytes != null
                  ? ' (${Formatters.formatBytes(format.estimatedSizeBytes!)})'
                  : '';

              return ChoiceChip(
                label: Text('${format.label}$sizeStr'),
                selected: isSelected,
                selectedColor: AppColors.primary.withOpacity(0.2),
                backgroundColor: AppColors.glassSurface,
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.glassBorder,
                  width: 1,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 12,
                ),
                onSelected: (_) => onSelectFormat(format),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: GlassButton(
              label: 'Download Video (${selectedFormat?.resolution ?? '720p'})',
              icon: Icons.download_rounded,
              onPressed: onStartDownload,
              isPrimary: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _DownloadItemCard extends StatelessWidget {
  final DownloadItem item;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCancel;
  final VoidCallback onPlay;

  const _DownloadItemCard({
    required this.item,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: AppTypography.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _buildBadge(),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${Formatters.formatBytes(item.downloadedBytes)} of ${Formatters.formatBytes(item.fileSize)}',
                style: AppTypography.bodySmall,
              ),
              if (item.isDownloading)
                Text(
                  Formatters.formatSpeed(item.speedBytesPerSec),
                  style: AppTypography.bodySmall.copyWith(color: AppColors.primary),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: item.progress,
              backgroundColor: AppColors.glassBorder,
              valueColor: AlwaysStoppedAnimation<Color>(
                item.isCompleted
                    ? AppColors.success
                    : (item.isFailed ? AppColors.error : AppColors.primary),
              ),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (item.isDownloading) ...[
                TextButton.icon(
                  onPressed: onPause,
                  icon: const Icon(Icons.pause_rounded, size: 16),
                  label: const Text('Pause'),
                ),
              ] else if (item.isPaused || item.isFailed) ...[
                TextButton.icon(
                  onPressed: onResume,
                  icon: const Icon(Icons.play_arrow_rounded, size: 16),
                  label: const Text('Resume'),
                ),
              ] else if (item.isCompleted) ...[
                TextButton.icon(
                  onPressed: onPlay,
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 18),
                  label: const Text('Play Video'),
                ),
              ],
              TextButton.icon(
                onPressed: onCancel,
                style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Remove'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge() {
    switch (item.status) {
      case DownloadStatus.downloading:
        return StatusBadge(
          label: '${Formatters.formatPercent(item.progress)} ${item.quality}',
          type: BadgeType.primary,
        );
      case DownloadStatus.paused:
        return const StatusBadge(label: 'Paused', type: BadgeType.warning);
      case DownloadStatus.completed:
        return StatusBadge(label: 'Completed (${item.quality})', type: BadgeType.success);
      case DownloadStatus.failed:
        return const StatusBadge(label: 'Failed', type: BadgeType.error);
      case DownloadStatus.cancelled:
        return const StatusBadge(label: 'Cancelled', type: BadgeType.neutral);
      case DownloadStatus.pending:
        return const StatusBadge(label: 'Pending', type: BadgeType.neutral);
    }
  }
}
