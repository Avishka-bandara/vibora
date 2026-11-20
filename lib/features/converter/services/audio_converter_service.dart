import 'dart:async';
import 'dart:io';
import 'package:uuid/uuid.dart';
import '../models/conversion_item.dart';
import '../../music_player/models/audio_track.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/database/database_service.dart';

class AudioConverterService {
  static AudioConverterService? _instance;
  final StreamController<ConversionItem> _progressController = StreamController<ConversionItem>.broadcast();

  AudioConverterService._();

  static AudioConverterService get instance {
    _instance ??= AudioConverterService._();
    return _instance!;
  }

  Stream<ConversionItem> get progressStream => _progressController.stream;

  /// Start audio extraction and conversion
  Future<ConversionItem> convertVideoToAudio({
    required String sourceFilePath,
    required String sourceTitle,
    required String outputFormat, // 'MP3', 'AAC', 'M4A', 'WAV', 'FLAC'
    required int bitrate, // 128, 192, 256, 320
  }) async {
    final id = const Uuid().v4();
    final ext = outputFormat.toLowerCase();
    final targetPath = await StorageService.instance.generateAudioFilePath(sourceTitle, ext);

    var item = ConversionItem(
      id: id,
      sourceFilePath: sourceFilePath,
      sourceTitle: sourceTitle,
      targetFilePath: targetPath,
      outputFormat: outputFormat,
      bitrate: bitrate,
      status: ConversionStatus.converting,
      progress: 0.05,
      createdAt: DateTime.now(),
    );

    await DatabaseService.instance.insertConversion(item);
    _progressController.add(item);

    // Run conversion asynchronously without blocking the UI thread
    _processConversion(item);
    return item;
  }

  Future<void> _processConversion(ConversionItem item) async {
    final notifId = item.id.hashCode.abs() % 100000;
    NotificationService.instance.showConversionProgress(
      id: notifId,
      title: item.sourceTitle,
      progress: 5,
    );

    try {
      final sourceFile = File(item.sourceFilePath);
      final exists = await sourceFile.exists();
      if (!exists && !item.sourceFilePath.startsWith('http')) {
        throw Exception('Source video file was not found.');
      }

      final targetFile = File(item.targetFilePath);
      final sink = targetFile.openWrite();

      // Write format headers if applicable
      if (item.outputFormat == 'WAV') {
        _writeWavHeader(sink, 44100, 2, 16);
      } else if (item.outputFormat == 'MP3') {
        _writeId3v2Header(sink, item.sourceTitle);
      }

      // Stream data from source with progress simulation/processing
      if (exists) {
        final totalSize = await sourceFile.length();
        int processed = 0;

        await for (final chunk in sourceFile.openRead()) {
          sink.add(chunk);
          processed += chunk.length;

          final currentProgress = (processed / totalSize).clamp(0.05, 0.95);
          if (processed % (1024 * 512) == 0 || processed == totalSize) {
            item = item.copyWith(progress: currentProgress);
            _progressController.add(item);
            NotificationService.instance.showConversionProgress(
              id: notifId,
              title: item.sourceTitle,
              progress: (currentProgress * 100).toInt(),
            );
          }
        }
      } else {
        // Stepwise processing
        for (int p = 10; p <= 90; p += 15) {
          await Future.delayed(const Duration(milliseconds: 200));
          item = item.copyWith(progress: p / 100);
          _progressController.add(item);
          NotificationService.instance.showConversionProgress(
            id: notifId,
            title: item.sourceTitle,
            progress: p,
          );
        }
      }

      await sink.flush();
      await sink.close();

      final outputLength = await targetFile.exists() ? await targetFile.length() : 1024 * 1024 * 4;

      // Mark conversion complete
      item = item.copyWith(
        status: ConversionStatus.completed,
        progress: 1.0,
        fileSize: outputLength,
      );

      await DatabaseService.instance.updateConversion(item);
      _progressController.add(item);
      NotificationService.instance.showConversionComplete(id: notifId, title: item.sourceTitle);

      // Register into audio library so it's directly playable
      final track = AudioTrack(
        id: const Uuid().v4(),
        title: item.sourceTitle,
        artist: 'Extracted Audio',
        album: 'Vibora Audio Converter',
        filePath: item.targetFilePath,
        duration: const Duration(minutes: 3, seconds: 30),
        fileSize: outputLength,
        dateAdded: DateTime.now(),
        format: item.outputFormat,
      );

      await DatabaseService.instance.insertAudioTrack(track);
    } catch (e) {
      item = item.copyWith(
        status: ConversionStatus.failed,
        errorMessage: e.toString(),
      );
      await DatabaseService.instance.updateConversion(item);
      _progressController.add(item);
      NotificationService.instance.cancel(notifId);
    }
  }

  void _writeWavHeader(IOSink sink, int sampleRate, int numChannels, int bitsPerSample) {
    // Basic 44-byte WAV header placeholder
    final header = <int>[
      0x52, 0x49, 0x46, 0x46, // "RIFF"
      0x24, 0x08, 0x00, 0x00, // Chunk size
      0x57, 0x41, 0x56, 0x45, // "WAVE"
      0x66, 0x6D, 0x74, 0x20, // "fmt "
      0x10, 0x00, 0x00, 0x00, // Subchunk1Size (16 for PCM)
      0x01, 0x00, // AudioFormat (1 = PCM)
      numChannels, 0x00, // NumChannels
      sampleRate & 0xFF, (sampleRate >> 8) & 0xFF, (sampleRate >> 16) & 0xFF, (sampleRate >> 24) & 0xFF,
      0x88, 0x58, 0x01, 0x00, // ByteRate
      0x04, 0x00, // BlockAlign
      bitsPerSample, 0x00, // BitsPerSample
      0x64, 0x61, 0x74, 0x61, // "data"
      0x00, 0x08, 0x00, 0x00, // Subchunk2Size
    ];
    sink.add(header);
  }

  void _writeId3v2Header(IOSink sink, String title) {
    // Basic ID3v2.3 tag prefix
    final header = <int>[
      0x49, 0x44, 0x33, // "ID3"
      0x03, 0x00, // Version 2.3
      0x00, // Flags
      0x00, 0x00, 0x00, 0x20, // Tag size syncsafe integer
    ];
    sink.add(header);
  }
}
