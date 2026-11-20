enum DownloadStatus {
  pending,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

/// Represents a media download task (video or audio)
class DownloadItem {
  final String id;
  final String url;
  final String title;
  final String mediaType; // 'video' or 'audio'
  final String quality; // '1080p', '720p', '320kbps'
  final String filePath;
  final int fileSize;
  final int downloadedBytes;
  final DownloadStatus status;
  final String? thumbnailPath;
  final int? durationSeconds;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? errorMessage;
  final double speedBytesPerSec;

  const DownloadItem({
    required this.id,
    required this.url,
    required this.title,
    required this.mediaType,
    required this.quality,
    required this.filePath,
    required this.fileSize,
    required this.downloadedBytes,
    required this.status,
    this.thumbnailPath,
    this.durationSeconds,
    required this.createdAt,
    this.completedAt,
    this.errorMessage,
    this.speedBytesPerSec = 0,
  });

  double get progress {
    if (fileSize <= 0) return 0.0;
    return (downloadedBytes / fileSize).clamp(0.0, 1.0);
  }

  bool get isCompleted => status == DownloadStatus.completed;
  bool get isDownloading => status == DownloadStatus.downloading;
  bool get isPaused => status == DownloadStatus.paused;
  bool get isFailed => status == DownloadStatus.failed;

  DownloadItem copyWith({
    String? id,
    String? url,
    String? title,
    String? mediaType,
    String? quality,
    String? filePath,
    int? fileSize,
    int? downloadedBytes,
    DownloadStatus? status,
    String? thumbnailPath,
    int? durationSeconds,
    DateTime? createdAt,
    DateTime? completedAt,
    String? errorMessage,
    double? speedBytesPerSec,
  }) {
    return DownloadItem(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      mediaType: mediaType ?? this.mediaType,
      quality: quality ?? this.quality,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      status: status ?? this.status,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      errorMessage: errorMessage ?? this.errorMessage,
      speedBytesPerSec: speedBytesPerSec ?? this.speedBytesPerSec,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'title': title,
      'media_type': mediaType,
      'quality': quality,
      'file_path': filePath,
      'file_size': fileSize,
      'downloaded_bytes': downloadedBytes,
      'status': status.name,
      'thumbnail_path': thumbnailPath,
      'duration_seconds': durationSeconds,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'error_message': errorMessage,
    };
  }

  factory DownloadItem.fromMap(Map<String, dynamic> map) {
    return DownloadItem(
      id: map['id'] as String,
      url: map['url'] as String,
      title: map['title'] as String,
      mediaType: map['media_type'] as String,
      quality: map['quality'] as String,
      filePath: map['file_path'] as String,
      fileSize: (map['file_size'] as num?)?.toInt() ?? 0,
      downloadedBytes: (map['downloaded_bytes'] as num?)?.toInt() ?? 0,
      status: DownloadStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => DownloadStatus.pending,
      ),
      thumbnailPath: map['thumbnail_path'] as String?,
      durationSeconds: (map['duration_seconds'] as num?)?.toInt(),
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
      completedAt: map['completed_at'] != null ? DateTime.tryParse(map['completed_at'] as String) : null,
      errorMessage: map['error_message'] as String?,
    );
  }
}
