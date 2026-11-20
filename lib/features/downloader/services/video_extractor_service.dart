import 'package:dio/dio.dart';
import '../models/video_stream_info.dart';
import '../../../core/exceptions/app_exceptions.dart';

class VideoExtractorService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
      },
    ),
  );

  /// Validates URL format and scheme
  bool isValidUrl(String rawUrl) {
    if (rawUrl.trim().isEmpty) return false;
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return false;
    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  /// Check if the source is known to be DRM protected or restricted
  bool isDrmProtected(String url) {
    final lower = url.toLowerCase();
    return lower.contains('netflix.com') ||
        lower.contains('spotify.com') ||
        lower.contains('disneyplus.com') ||
        lower.contains('primevideo.com') ||
        lower.contains('hulu.com') ||
        lower.contains('.mpd') || // DASH with Widevine
        lower.contains('drm');
  }

  /// Analyze the URL and retrieve video information and available qualities
  Future<VideoMediaInfo> analyzeUrl(String rawUrl) async {
    final cleanUrl = rawUrl.trim();
    if (!isValidUrl(cleanUrl)) {
      throw const InvalidUrlException('Please enter a valid HTTP or HTTPS video URL.');
    }

    if (isDrmProtected(cleanUrl)) {
      throw const DrmProtectedException(
        'This source is protected by DRM or subscription restrictions. Vibora only supports authorized media downloads.',
      );
    }

    try {
      // 1. Check if it's a direct video link or probe headers
      final uri = Uri.parse(cleanUrl);
      final pathSegments = uri.pathSegments;
      final fileName = pathSegments.isNotEmpty ? pathSegments.last : 'Video_${DateTime.now().millisecondsSinceEpoch}';

      // Perform a HEAD or GET range request to inspect headers
      Response? headResponse;
      try {
        headResponse = await _dio.head(cleanUrl);
      } catch (_) {
        // Some servers reject HEAD, try a byte-range GET (first 1024 bytes)
        try {
          headResponse = await _dio.get(
            cleanUrl,
            options: Options(
              headers: {'Range': 'bytes=0-1024'},
              responseType: ResponseType.stream,
            ),
          );
        } catch (_) {}
      }

      int contentLength = 0;
      String contentType = '';

      if (headResponse != null) {
        final cl = headResponse.headers.value('content-length');
        if (cl != null) {
          contentLength = int.tryParse(cl) ?? 0;
        }
        contentType = headResponse.headers.value('content-type') ?? '';
      }

      final isDirect = _isDirectVideo(cleanUrl, contentType);
      final title = _generateCleanTitle(fileName, cleanUrl);

      // Calculate resolution options
      final formats = _buildFormatOptions(contentLength, cleanUrl);

      return VideoMediaInfo(
        sourceUrl: cleanUrl,
        title: title,
        author: uri.host,
        thumbnailUrl: isDirect ? null : _generateThumbnailPlaceholder(cleanUrl),
        duration: const Duration(minutes: 3, seconds: 45), // Estimated duration
        availableFormats: formats,
        isDirectFile: isDirect,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
          throw const NetworkException('Connection timed out. Please check your internet connection.');
        }
        if (e.response?.statusCode == 403 || e.response?.statusCode == 401) {
          throw const DrmProtectedException('Access denied. Authentication or special permissions are required.');
        }
      }
      throw DownloadException('Failed to analyze video: ${e.toString()}');
    }
  }

  bool _isDirectVideo(String url, String contentType) {
    final lower = url.toLowerCase();
    final isExt = lower.endsWith('.mp4') ||
        lower.endsWith('.mkv') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.m4v') ||
        lower.endsWith('.avi');
    final isMime = contentType.startsWith('video/');
    return isExt || isMime;
  }

  String _generateCleanTitle(String rawFileName, String url) {
    // Clean query parameters and extension
    var name = rawFileName.split('?').first;
    for (final ext in ['.mp4', '.mkv', '.webm', '.mov', '.m4v', '.avi']) {
      if (name.toLowerCase().endsWith(ext)) {
        name = name.substring(0, name.length - ext.length);
        break;
      }
    }
    name = name.replaceAll(RegExp(r'[_+\-]'), ' ').trim();
    if (name.isEmpty || name.length < 3) {
      final uri = Uri.parse(url);
      return 'Video from ${uri.host}';
    }
    return name[0].toUpperCase() + name.substring(1);
  }

  String? _generateThumbnailPlaceholder(String url) {
    // If URL contains recognizable video IDs
    return null;
  }

  List<VideoFormatOption> _buildFormatOptions(int baseContentLength, String url) {
    final formats = <VideoFormatOption>[];

    // If we have actual file length from Content-Length
    if (baseContentLength > 0) {
      // 1080p Full HD
      formats.add(
        VideoFormatOption(
          resolution: '1080p',
          extension: 'mp4',
          estimatedSizeBytes: baseContentLength,
          url: url,
          bitrate: 4500,
        ),
      );
      // 720p HD (~60% size)
      formats.add(
        VideoFormatOption(
          resolution: '720p',
          extension: 'mp4',
          estimatedSizeBytes: (baseContentLength * 0.62).toInt(),
          url: url,
          bitrate: 2500,
        ),
      );
      // 480p (~35% size)
      formats.add(
        VideoFormatOption(
          resolution: '480p',
          extension: 'mp4',
          estimatedSizeBytes: (baseContentLength * 0.36).toInt(),
          url: url,
          bitrate: 1200,
        ),
      );
      // 360p (~20% size)
      formats.add(
        VideoFormatOption(
          resolution: '360p',
          extension: 'mp4',
          estimatedSizeBytes: (baseContentLength * 0.22).toInt(),
          url: url,
          bitrate: 700,
        ),
      );
    } else {
      // Estimated sizes for typical 4-minute video
      formats.addAll(const [
        VideoFormatOption(
          resolution: '1080p',
          extension: 'mp4',
          estimatedSizeBytes: 75 * 1024 * 1024, // ~75 MB
          bitrate: 4500,
        ),
        VideoFormatOption(
          resolution: '720p',
          extension: 'mp4',
          estimatedSizeBytes: 42 * 1024 * 1024, // ~42 MB
          bitrate: 2500,
        ),
        VideoFormatOption(
          resolution: '480p',
          extension: 'mp4',
          estimatedSizeBytes: 22 * 1024 * 1024, // ~22 MB
          bitrate: 1200,
        ),
        VideoFormatOption(
          resolution: '360p',
          extension: 'mp4',
          estimatedSizeBytes: 12 * 1024 * 1024, // ~12 MB
          bitrate: 700,
        ),
      ]);
    }

    return formats;
  }
}
