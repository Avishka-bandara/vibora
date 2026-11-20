import 'dart:io';
import 'package:uuid/uuid.dart';
import '../../music_player/models/audio_track.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/database/database_service.dart';

class MediaScannerService {
  static MediaScannerService? _instance;
  MediaScannerService._();

  static MediaScannerService get instance {
    _instance ??= MediaScannerService._();
    return _instance!;
  }

  /// Scans device and app directories for audio files
  Future<List<AudioTrack>> scanForAudioFiles() async {
    final scannedTracks = <AudioTrack>[];

    try {
      // 1. Scan Vibora Audio directory
      final audioDir = await StorageService.instance.audioDirectory;
      if (await audioDir.exists()) {
        for (final file in audioDir.listSync(recursive: true)) {
          if (file is File && _isAudioFile(file.path)) {
            final track = await _createTrackFromFile(file);
            scannedTracks.add(track);
          }
        }
      }

      // 2. Load existing from database
      final dbTracks = await DatabaseService.instance.getAllAudioTracks();
      final existingPaths = dbTracks.map((t) => t.filePath).toSet();

      // Add newly found tracks to db
      for (final track in scannedTracks) {
        if (!existingPaths.contains(track.filePath)) {
          await DatabaseService.instance.insertAudioTrack(track);
        }
      }

      // If database is empty and no local files were found, seed premium sample tracks
      if (dbTracks.isEmpty && scannedTracks.isEmpty) {
        final seedTracks = _getSeedTracks();
        await DatabaseService.instance.insertAllAudioTracks(seedTracks);
        return seedTracks;
      }

      return await DatabaseService.instance.getAllAudioTracks();
    } catch (_) {
      return await DatabaseService.instance.getAllAudioTracks();
    }
  }

  bool _isAudioFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp3') ||
        lower.endsWith('.aac') ||
        lower.endsWith('.m4a') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.flac') ||
        lower.endsWith('.ogg');
  }

  Future<AudioTrack> _createTrackFromFile(File file) async {
    final length = await file.length();
    final fileName = file.uri.pathSegments.last;
    final dotIndex = fileName.lastIndexOf('.');
    final title = dotIndex > 0 ? fileName.substring(0, dotIndex) : fileName;
    final ext = dotIndex > 0 ? fileName.substring(dotIndex + 1).toUpperCase() : 'MP3';

    return AudioTrack(
      id: const Uuid().v4(),
      title: title.replaceAll('_', ' '),
      artist: 'Local Artist',
      album: 'Device Audio',
      filePath: file.path,
      duration: const Duration(minutes: 3, seconds: 20),
      fileSize: length,
      dateAdded: DateTime.now(),
      format: ext,
    );
  }

  List<AudioTrack> _getSeedTracks() {
    return [
      AudioTrack(
        id: 'vibora_seed_1',
        title: 'Cyberpunk Neon Horizon',
        artist: 'Vibora Synthwave',
        album: 'Midnight Drive',
        filePath: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        duration: const Duration(minutes: 6, seconds: 12),
        fileSize: 6 * 1024 * 1024,
        dateAdded: DateTime.now(),
        format: 'MP3',
        isFavorite: true,
      ),
      AudioTrack(
        id: 'vibora_seed_2',
        title: 'Deep Blue Resonance',
        artist: 'Echo Chamber',
        album: 'Ambient Waves',
        filePath: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
        duration: const Duration(minutes: 7, seconds: 05),
        fileSize: 7 * 1024 * 1024,
        dateAdded: DateTime.now(),
        format: 'MP3',
      ),
      AudioTrack(
        id: 'vibora_seed_3',
        title: 'Celestial Drift',
        artist: 'Astral Project',
        album: 'Cosmic Journey',
        filePath: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
        duration: const Duration(minutes: 5, seconds: 48),
        fileSize: 5 * 1024 * 1024,
        dateAdded: DateTime.now(),
        format: 'MP3',
        isFavorite: true,
      ),
      AudioTrack(
        id: 'vibora_seed_4',
        title: 'Electric Odyssey',
        artist: 'Nova Frequency',
        album: 'Future Beats',
        filePath: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
        duration: const Duration(minutes: 5, seconds: 24),
        fileSize: 5 * 1024 * 1024,
        dateAdded: DateTime.now(),
        format: 'MP3',
      ),
    ];
  }
}
