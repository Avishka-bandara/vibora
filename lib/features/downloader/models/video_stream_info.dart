/// Represents a selectable video resolution / stream format
class VideoFormatOption {
  final String resolution; // e.g., '1080p', '720p', '480p', '360p'
  final String extension; // 'mp4', 'webm', 'mkv'
  final int? estimatedSizeBytes;
  final String? url;
  final bool hasAudio;
  final int? bitrate;

  const VideoFormatOption({
    required this.resolution,
    this.extension = 'mp4',
    this.estimatedSizeBytes,
    this.url,
    this.hasAudio = true,
    this.bitrate,
  });

  String get label {
    switch (resolution) {
      case '1080p':
        return '1080p (Full HD)';
      case '720p':
        return '720p (HD)';
      case '480p':
        return '480p (SD)';
      case '360p':
        return '360p';
      default:
        return resolution;
    }
  }
}

/// Metadata extracted from a video URL or local file
class VideoMediaInfo {
  final String sourceUrl;
  final String title;
  final String? author;
  final String? thumbnailUrl;
  final Duration? duration;
  final List<VideoFormatOption> availableFormats;
  final bool isDirectFile;

  const VideoMediaInfo({
    required this.sourceUrl,
    required this.title,
    this.author,
    this.thumbnailUrl,
    this.duration,
    required this.availableFormats,
    this.isDirectFile = false,
  });
}
