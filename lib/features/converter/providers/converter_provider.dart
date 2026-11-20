import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/conversion_item.dart';
import '../services/audio_converter_service.dart';
import '../../../core/database/database_service.dart';

class ConverterState {
  final String? selectedVideoPath;
  final String? selectedVideoTitle;
  final int? selectedVideoSize;
  final String selectedFormat; // 'MP3', 'AAC', 'M4A', 'WAV', 'FLAC'
  final int selectedBitrate; // 128, 192, 256, 320
  final bool isConverting;
  final ConversionItem? currentConversion;
  final List<ConversionItem> history;
  final String? errorMessage;

  const ConverterState({
    this.selectedVideoPath,
    this.selectedVideoTitle,
    this.selectedVideoSize,
    this.selectedFormat = 'MP3',
    this.selectedBitrate = 320,
    this.isConverting = false,
    this.currentConversion,
    this.history = const [],
    this.errorMessage,
  });

  bool get hasSelectedVideo => selectedVideoPath != null;

  ConverterState copyWith({
    String? selectedVideoPath,
    String? selectedVideoTitle,
    int? selectedVideoSize,
    String? selectedFormat,
    int? selectedBitrate,
    bool? isConverting,
    ConversionItem? currentConversion,
    List<ConversionItem>? history,
    String? errorMessage,
    bool clearSelected = false,
    bool clearError = false,
  }) {
    return ConverterState(
      selectedVideoPath: clearSelected ? null : (selectedVideoPath ?? this.selectedVideoPath),
      selectedVideoTitle: clearSelected ? null : (selectedVideoTitle ?? this.selectedVideoTitle),
      selectedVideoSize: clearSelected ? null : (selectedVideoSize ?? this.selectedVideoSize),
      selectedFormat: selectedFormat ?? this.selectedFormat,
      selectedBitrate: selectedBitrate ?? this.selectedBitrate,
      isConverting: isConverting ?? this.isConverting,
      currentConversion: currentConversion ?? this.currentConversion,
      history: history ?? this.history,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ConverterNotifier extends StateNotifier<ConverterState> {
  final AudioConverterService _converterService;

  ConverterNotifier(this._converterService) : super(const ConverterState()) {
    _init();
  }

  Future<void> _init() async {
    await loadHistory();
    _converterService.progressStream.listen((item) {
      final index = state.history.indexWhere((h) => h.id == item.id);
      final updatedHistory = List<ConversionItem>.from(state.history);
      if (index >= 0) {
        updatedHistory[index] = item;
      } else {
        updatedHistory.insert(0, item);
      }

      state = state.copyWith(
        currentConversion: item.status == ConversionStatus.converting ? item : state.currentConversion,
        isConverting: item.status == ConversionStatus.converting,
        history: updatedHistory,
      );
    });
  }

  Future<void> loadHistory() async {
    final list = await DatabaseService.instance.getAllConversions();
    state = state.copyWith(history: list);
  }

  void selectVideo({
    required String path,
    required String title,
    int? size,
  }) {
    state = state.copyWith(
      selectedVideoPath: path,
      selectedVideoTitle: title,
      selectedVideoSize: size,
      clearError: true,
    );
  }

  void clearSelectedVideo() {
    state = state.copyWith(clearSelected: true);
  }

  void setFormat(String format) {
    state = state.copyWith(selectedFormat: format);
  }

  void setBitrate(int bitrate) {
    state = state.copyWith(selectedBitrate: bitrate);
  }

  Future<void> startConversion() async {
    final path = state.selectedVideoPath;
    final title = state.selectedVideoTitle ?? 'Converted_Audio';

    if (path == null) {
      state = state.copyWith(errorMessage: 'Please select a video file or URL first.');
      return;
    }

    state = state.copyWith(isConverting: true, clearError: true);

    try {
      final item = await _converterService.convertVideoToAudio(
        sourceFilePath: path,
        sourceTitle: title,
        outputFormat: state.selectedFormat,
        bitrate: state.selectedBitrate,
      );
      state = state.copyWith(currentConversion: item);
    } catch (e) {
      state = state.copyWith(
        isConverting: false,
        errorMessage: 'Conversion failed: ${e.toString()}',
      );
    }
  }
}

final audioConverterServiceProvider = Provider<AudioConverterService>((ref) {
  return AudioConverterService.instance;
});

final converterProvider = StateNotifierProvider<ConverterNotifier, ConverterState>((ref) {
  final service = ref.watch(audioConverterServiceProvider);
  return ConverterNotifier(service);
});
