import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/download_item.dart';
import '../models/video_stream_info.dart';
import '../services/video_extractor_service.dart';
import '../services/download_service.dart';
import '../../../core/database/database_service.dart';

class DownloaderState {
  final String url;
  final bool isAnalyzing;
  final VideoMediaInfo? videoInfo;
  final VideoFormatOption? selectedFormat;
  final List<DownloadItem> downloads;
  final String? errorMessage;

  const DownloaderState({
    this.url = '',
    this.isAnalyzing = false,
    this.videoInfo,
    this.selectedFormat,
    this.downloads = const [],
    this.errorMessage,
  });

  bool get hasInfo => videoInfo != null;
  bool get hasError => errorMessage != null;

  List<DownloadItem> get activeDownloads =>
      downloads.where((d) => d.status == DownloadStatus.downloading || d.status == DownloadStatus.paused).toList();

  List<DownloadItem> get completedDownloads =>
      downloads.where((d) => d.status == DownloadStatus.completed).toList();

  DownloaderState copyWith({
    String? url,
    bool? isAnalyzing,
    VideoMediaInfo? videoInfo,
    VideoFormatOption? selectedFormat,
    List<DownloadItem>? downloads,
    String? errorMessage,
    bool clearError = false,
    bool clearInfo = false,
  }) {
    return DownloaderState(
      url: url ?? this.url,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      videoInfo: clearInfo ? null : (videoInfo ?? this.videoInfo),
      selectedFormat: clearInfo ? null : (selectedFormat ?? this.selectedFormat),
      downloads: downloads ?? this.downloads,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DownloaderNotifier extends StateNotifier<DownloaderState> {
  final VideoExtractorService _extractorService;
  final DownloadService _downloadService;

  DownloaderNotifier(this._extractorService, this._downloadService) : super(const DownloaderState()) {
    _init();
  }

  Future<void> _init() async {
    await loadDownloads();
    _downloadService.progressStream.listen((updatedItem) {
      final index = state.downloads.indexWhere((d) => d.id == updatedItem.id);
      if (index >= 0) {
        final list = List<DownloadItem>.from(state.downloads);
        if (updatedItem.status == DownloadStatus.cancelled) {
          list.removeAt(index);
        } else {
          list[index] = updatedItem;
        }
        state = state.copyWith(downloads: list);
      } else if (updatedItem.status != DownloadStatus.cancelled) {
        state = state.copyWith(downloads: [updatedItem, ...state.downloads]);
      }
    });
  }

  Future<void> loadDownloads() async {
    final list = await DatabaseService.instance.getAllDownloads();
    state = state.copyWith(downloads: list);
  }

  void setUrl(String url) {
    state = state.copyWith(url: url, clearError: true);
  }

  void clearUrl() {
    state = state.copyWith(url: '', clearInfo: true, clearError: true);
  }

  void selectFormat(VideoFormatOption format) {
    state = state.copyWith(selectedFormat: format);
  }

  Future<void> analyzeUrl([String? inputUrl]) async {
    final urlToAnalyze = inputUrl ?? state.url;
    if (urlToAnalyze.trim().isEmpty) {
      state = state.copyWith(errorMessage: 'Please enter a video URL.');
      return;
    }

    state = state.copyWith(isAnalyzing: true, clearError: true, clearInfo: true);

    try {
      final info = await _extractorService.analyzeUrl(urlToAnalyze);
      final defaultFormat = info.availableFormats.firstWhere(
        (f) => f.resolution == '720p',
        orElse: () => info.availableFormats.first,
      );

      state = state.copyWith(
        isAnalyzing: false,
        videoInfo: info,
        selectedFormat: defaultFormat,
      );
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> startDownload() async {
    final info = state.videoInfo;
    final format = state.selectedFormat;
    if (info == null || format == null) return;

    try {
      await _downloadService.startDownload(
        videoInfo: info,
        formatOption: format,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to initiate download: $e');
    }
  }

  void pauseDownload(DownloadItem item) {
    _downloadService.pauseDownload(item);
  }

  void resumeDownload(DownloadItem item) {
    _downloadService.resumeDownload(item);
  }

  Future<void> cancelDownload(DownloadItem item) async {
    await _downloadService.cancelDownload(item);
  }
}

final videoExtractorServiceProvider = Provider<VideoExtractorService>((ref) {
  return VideoExtractorService();
});

final downloadServiceProvider = Provider<DownloadService>((ref) {
  return DownloadService.instance;
});

final downloaderProvider = StateNotifierProvider<DownloaderNotifier, DownloaderState>((ref) {
  final extractor = ref.watch(videoExtractorServiceProvider);
  final downloader = ref.watch(downloadServiceProvider);
  return DownloaderNotifier(extractor, downloader);
});
