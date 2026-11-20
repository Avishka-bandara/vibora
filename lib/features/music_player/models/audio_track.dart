/// Represents a playable audio track in the music library
class AudioTrack {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String filePath;
  final Duration duration;
  final int fileSize;
  final String? artworkPath;
  final bool isFavorite;
  final DateTime dateAdded;
  final String format; // MP3, AAC, M4A, etc.

  const AudioTrack({
    required this.id,
    required this.title,
    this.artist = 'Unknown Artist',
    this.album = 'Unknown Album',
    required this.filePath,
    required this.duration,
    required this.fileSize,
    this.artworkPath,
    this.isFavorite = false,
    required this.dateAdded,
    this.format = 'MP3',
  });

  AudioTrack copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? filePath,
    Duration? duration,
    int? fileSize,
    String? artworkPath,
    bool? isFavorite,
    DateTime? dateAdded,
    String? format,
  }) {
    return AudioTrack(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      filePath: filePath ?? this.filePath,
      duration: duration ?? this.duration,
      fileSize: fileSize ?? this.fileSize,
      artworkPath: artworkPath ?? this.artworkPath,
      isFavorite: isFavorite ?? this.isFavorite,
      dateAdded: dateAdded ?? this.dateAdded,
      format: format ?? this.format,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'file_path': filePath,
      'duration_ms': duration.inMilliseconds,
      'file_size': fileSize,
      'artwork_path': artworkPath,
      'is_favorite': isFavorite ? 1 : 0,
      'date_added': dateAdded.toIso8601String(),
      'format': format,
    };
  }

  factory AudioTrack.fromMap(Map<String, dynamic> map) {
    return AudioTrack(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String? ?? 'Unknown Artist',
      album: map['album'] as String? ?? 'Unknown Album',
      filePath: map['file_path'] as String,
      duration: Duration(milliseconds: (map['duration_ms'] as num?)?.toInt() ?? 0),
      fileSize: (map['file_size'] as num?)?.toInt() ?? 0,
      artworkPath: map['artwork_path'] as String?,
      isFavorite: (map['is_favorite'] as int?) == 1,
      dateAdded: DateTime.tryParse(map['date_added'] as String? ?? '') ?? DateTime.now(),
      format: map['format'] as String? ?? 'MP3',
    );
  }
}
