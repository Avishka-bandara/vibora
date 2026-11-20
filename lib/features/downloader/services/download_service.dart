import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../models/download_item.dart';
import '../models/video_stream_info.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/database/database_service.dart';

class DownloadService {
  static DownloadService? _instance;
  final Dio _dio = Dio();
  final Map<String, CancelToken> _cancelTokens = {};
  final Map<String, int> _lastTimestampMap = {};
  final Map<String, int> _lastBytesMap = {};

  final StreamController<DownloadItem> _progressController = StreamController<DownloadItem>.broadcast();
  Stream<DownloadItem> get progressStream => _progressController.stream;

  DownloadService._();

  static DownloadService get instance {
    _instance ??= DownloadService._();
    return _instance!;
  }

  /// Start a new download
  Future<DownloadItem> startDownload({
    required VideoMediaInfo videoInfo,
    required VideoFormatOption formatOption,
  }) async {
    final id = const Uuid().v4();
    final fileName = '${videoInfo.title}_${formatOption.resolution}';
    final targetPath = await StorageService.instance.generateVideoFilePath(fileName, formatOption.extension);

    var item = DownloadItem(
      id: id,
      url: videoInfo.sourceUrl,
      title: videoInfo.title,
      mediaType: 'video',
      quality: formatOption.resolution,
      filePath: targetPath,
      fileSize: formatOption.estimatedSizeBytes ?? 0,
      downloadedBytes: 0,
      status: DownloadStatus.downloading,
      thumbnailPath: videoInfo.thumbnailUrl,
      durationSeconds: videoInfo.duration?.inSeconds,
      createdAt: DateTime.now(),
    );

    await DatabaseService.instance.insertDownload(item);
    _progressController.add(item);

    _executeDownload(item);
    return item;
  }

  Future<void> _executeDownload(DownloadItem item) async {
    final cancelToken = CancelToken();
    _cancelTokens[item.id] = cancelToken;

    final targetFile = File(item.filePath);
    int existingBytes = 0;
    if (await targetFile.exists()) {
      existingBytes = await targetFile.length();
    }

    _lastTimestampMap[item.id] = DateTime.now().millisecondsSinceEpoch;
    _lastBytesMap[item.id] = existingBytes;

    final notifId = item.id.hashCode.abs() % 100000;

    try {
      final options = Options(
        responseType: ResponseType.stream,
        headers: existingBytes > 0 ? {'Range': 'bytes=$existingBytes-'} : null,
      );

      final response = await _dio.get<ResponseBody>(
        item.url,
        options: options,
        cancelToken: cancelToken,
      );

      final stream = response.data?.stream;
      if (stream == null) {
        throw Exception('Unable to open response stream');
      }

      final totalBytes = (response.data?.contentLength ?? 0) + existingBytes;
      final effectiveTotal = totalBytes > existingBytes ? totalBytes : (item.fileSize > 0 ? item.fileSize : 10000000);

      final sink = targetFile.openWrite(mode: existingBytes > 0 ? FileMode.append : FileMode.write);

      int currentDownloaded = existingBytes;

      await for (final chunk in stream) {
        sink.add(chunk);
        currentDownloaded += chunk.length;

        final now = DateTime.now().millisecondsSinceEpoch;
        final lastTime = _lastTimestampMap[item.id] ?? now;
        final timeDiff = now - lastTime;

        double speed = 0;
        if (timeDiff >= 500) {
          final lastBytes = _lastBytesMap[item.id] ?? existingBytes;
          final bytesDiff = currentDownloaded - lastBytes;
          speed = (bytesDiff / (timeDiff / 1000));
          _lastTimestampMap[item.id] = now;
          _lastBytesMap[item.id] = currentDownloaded;

          item = item.copyWith(
            downloadedBytes: currentDownloaded,
            fileSize: effectiveTotal,
            speedBytesPerSec: speed,
          );

          _progressController.add(item);
          await DatabaseService.instance.updateDownload(item);

          NotificationService.instance.showDownloadProgress(
            id: notifId,
            title: item.title,
            progress: (item.progress * 100).toInt(),
            speed: '${(speed / (1024 * 1024)).toStringAsFixed(1)} MB/s',
          );
        }
      }

      await sink.flush();
      await sink.close();

      // Completed
      item = item.copyWith(
        status: DownloadStatus.completed,
        downloadedBytes: currentDownloaded,
        fileSize: currentDownloaded,
        completedAt: DateTime.now(),
        speedBytesPerSec: 0,
      );

      _progressController.add(item);
      await DatabaseService.instance.updateDownload(item);
      NotificationService.instance.showDownloadComplete(id: notifId, title: item.title);
    } catch (e) {
      if (CancelToken.isCancel(e as dynamic)) {
        item = item.copyWith(status: DownloadStatus.paused, speedBytesPerSec: 0);
        _progressController.add(item);
        await DatabaseService.instance.updateDownload(item);
        NotificationService.instance.cancel(notifId);
      } else {
        item = item.copyWith(
          status: DownloadStatus.failed,
          errorMessage: e.toString(),
          speedBytesPerSec: 0,
        );
        _progressController.add(item);
        await DatabaseService.instance.updateDownload(item);
        NotificationService.instance.showDownloadFailed(
          id: notifId,
          title: item.title,
          reason: 'Network interrupted',
        );
      }
    } finally {
      _cancelTokens.remove(item.id);
      _lastTimestampMap.remove(item.id);
      _lastBytesMap.remove(item.id);
    }
  }

  void pauseDownload(DownloadItem item) {
    final token = _cancelTokens[item.id];
    if (token != null && !token.isCancelled) {
      token.cancel('Paused by user');
    }
  }

  Future<void> resumeDownload(DownloadItem item) async {
    final updated = item.copyWith(status: DownloadStatus.downloading);
    _progressController.add(updated);
    await DatabaseService.instance.updateDownload(updated);
    _executeDownload(updated);
  }

  Future<void> cancelDownload(DownloadItem item) async {
    pauseDownload(item);
    await StorageService.instance.deleteFile(item.filePath);
    await DatabaseService.instance.deleteDownload(item.id);
    final cancelled = item.copyWith(status: DownloadStatus.cancelled);
    _progressController.add(cancelled);
    NotificationService.instance.cancel(item.id.hashCode.abs() % 100000);
  }
}
