enum ConversionStatus {
  pending,
  converting,
  completed,
  failed,
}

class ConversionItem {
  final String id;
  final String sourceFilePath;
  final String sourceTitle;
  final String targetFilePath;
  final String outputFormat; // MP3, AAC, M4A, WAV, FLAC
  final int bitrate; // 128, 192, 256, 320 kbps
  final ConversionStatus status;
  final double progress;
  final int? fileSize;
  final int? durationSeconds;
  final DateTime createdAt;
  final String? errorMessage;

  const ConversionItem({
    required this.id,
    required this.sourceFilePath,
    required this.sourceTitle,
    required this.targetFilePath,
    required this.outputFormat,
    required this.bitrate,
    required this.status,
    this.progress = 0.0,
    this.fileSize,
    this.durationSeconds,
    required this.createdAt,
    this.errorMessage,
  });

  ConversionItem copyWith({
    String? id,
    String? sourceFilePath,
    String? sourceTitle,
    String? targetFilePath,
    String? outputFormat,
    int? bitrate,
    ConversionStatus? status,
    double? progress,
    int? fileSize,
    int? durationSeconds,
    DateTime? createdAt,
    String? errorMessage,
  }) {
    return ConversionItem(
      id: id ?? this.id,
      sourceFilePath: sourceFilePath ?? this.sourceFilePath,
      sourceTitle: sourceTitle ?? this.sourceTitle,
      targetFilePath: targetFilePath ?? this.targetFilePath,
      outputFormat: outputFormat ?? this.outputFormat,
      bitrate: bitrate ?? this.bitrate,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      fileSize: fileSize ?? this.fileSize,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'source_file_path': sourceFilePath,
      'source_title': sourceTitle,
      'target_file_path': targetFilePath,
      'output_format': outputFormat,
      'bitrate': bitrate,
      'status': status.name,
      'progress': progress,
      'file_size': fileSize,
      'duration_seconds': durationSeconds,
      'created_at': createdAt.toIso8601String(),
      'error_message': errorMessage,
    };
  }

  factory ConversionItem.fromMap(Map<String, dynamic> map) {
    return ConversionItem(
      id: map['id'] as String,
      sourceFilePath: map['source_file_path'] as String,
      sourceTitle: map['source_title'] as String? ?? 'Converted Audio',
      targetFilePath: map['target_file_path'] as String,
      outputFormat: map['output_format'] as String,
      bitrate: (map['bitrate'] as num?)?.toInt() ?? 192,
      status: ConversionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ConversionStatus.pending,
      ),
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
      fileSize: (map['file_size'] as num?)?.toInt(),
      durationSeconds: (map['duration_seconds'] as num?)?.toInt(),
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
      errorMessage: map['error_message'] as String?,
    );
  }
}
