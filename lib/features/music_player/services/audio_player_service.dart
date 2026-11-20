import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/audio_track.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/database/database_service.dart';

enum PlayerRepeatMode {
  off,
  all,
  one,
}

class AudioPlayerService {
  static AudioPlayerService? _instance;
  final AudioPlayer _player = AudioPlayer();

  AudioPlayerService._() {
    _initListeners();
  }

  static AudioPlayerService get instance {
    _instance ??= AudioPlayerService._();
    return _instance!;
  }

  AudioPlayer get player => _player;

  // Active track and playlist
  AudioTrack? _currentTrack;
  List<AudioTrack> _playlist = [];
  int _currentIndex = -1;

  PlayerRepeatMode _repeatMode = PlayerRepeatMode.off;
  bool _isShuffle = false;
  double _speed = 1.0;

  final ValueNotifier<AudioTrack?> currentTrackNotifier = ValueNotifier<AudioTrack?>(null);
  final ValueNotifier<PlayerRepeatMode> repeatModeNotifier = ValueNotifier<PlayerRepeatMode>(PlayerRepeatMode.off);
  final ValueNotifier<bool> shuffleNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<double> speedNotifier = ValueNotifier<double>(1.0);
  final ValueNotifier<List<AudioTrack>> playlistNotifier = ValueNotifier<List<AudioTrack>>([]);

  AudioTrack? get currentTrack => _currentTrack;
  List<AudioTrack> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  PlayerRepeatMode get repeatMode => _repeatMode;
  bool get isShuffle => _isShuffle;
  double get speed => _speed;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<bool> get playingStream => _player.playingStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  void _initListeners() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handleTrackCompleted();
      }
    });

    // Save position periodically or on pause
    _player.positionStream.listen((pos) {
      if (_currentTrack != null && pos.inSeconds % 10 == 0) {
        PreferencesService.instance.setLastTrackPositionMs(pos.inMilliseconds);
      }
    });
  }

  Future<void> _handleTrackCompleted() async {
    if (_repeatMode == PlayerRepeatMode.one) {
      await _player.seek(Duration.zero);
      await _player.play();
    } else {
      await next();
    }
  }

  Future<void> playTrack(AudioTrack track, {List<AudioTrack>? playlist, int? index}) async {
    try {
      if (playlist != null && playlist.isNotEmpty) {
        _playlist = List.from(playlist);
        playlistNotifier.value = _playlist;
        _currentIndex = index ?? _playlist.indexWhere((t) => t.id == track.id);
        if (_currentIndex < 0) _currentIndex = 0;
      } else if (!_playlist.any((t) => t.id == track.id)) {
        _playlist = [track];
        playlistNotifier.value = _playlist;
        _currentIndex = 0;
      } else {
        _currentIndex = _playlist.indexWhere((t) => t.id == track.id);
      }

      _currentTrack = track;
      currentTrackNotifier.value = track;
      await PreferencesService.instance.setLastTrackId(track.id);

      // Load audio source
      if (track.filePath.startsWith('http://') || track.filePath.startsWith('https://')) {
        await _player.setUrl(track.filePath);
      } else if (track.filePath.startsWith('assets/')) {
        await _player.setAsset(track.filePath);
      } else {
        await _player.setFilePath(track.filePath);
      }

      await _player.setSpeed(_speed);
      await _player.play();
    } catch (e) {
      debugPrint('Error playing audio track: $e');
    }
  }

  Future<void> playPause() async {
    if (_currentTrack == null) {
      if (_playlist.isNotEmpty) {
        await playTrack(_playlist.first);
      }
      return;
    }

    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    if (_currentTrack != null) {
      await _player.play();
    }
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> next() async {
    if (_playlist.isEmpty) return;

    if (_isShuffle) {
      final nextIdx = (DateTime.now().millisecondsSinceEpoch % _playlist.length);
      _currentIndex = nextIdx;
      await playTrack(_playlist[_currentIndex]);
      return;
    }

    if (_currentIndex < _playlist.length - 1) {
      _currentIndex++;
      await playTrack(_playlist[_currentIndex]);
    } else if (_repeatMode == PlayerRepeatMode.all) {
      _currentIndex = 0;
      await playTrack(_playlist[0]);
    } else {
      await _player.seek(Duration.zero);
      await _player.pause();
    }
  }

  Future<void> previous() async {
    if (_playlist.isEmpty) return;

    // If played more than 3 seconds, restart current track
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }

    if (_currentIndex > 0) {
      _currentIndex--;
      await playTrack(_playlist[_currentIndex]);
    } else if (_repeatMode == PlayerRepeatMode.all) {
      _currentIndex = _playlist.length - 1;
      await playTrack(_playlist[_currentIndex]);
    } else {
      await _player.seek(Duration.zero);
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> seekForward([int seconds = 10]) async {
    final target = _player.position + Duration(seconds: seconds);
    final duration = _player.duration ?? Duration.zero;
    if (target > duration) {
      await _player.seek(duration);
    } else {
      await _player.seek(target);
    }
  }

  Future<void> seekBackward([int seconds = 10]) async {
    final target = _player.position - Duration(seconds: seconds);
    if (target < Duration.zero) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seek(target);
    }
  }

  Future<void> setSpeed(double newSpeed) async {
    _speed = newSpeed;
    speedNotifier.value = newSpeed;
    await _player.setSpeed(newSpeed);
    await PreferencesService.instance.setPlaybackSpeed(newSpeed);
  }

  void toggleRepeat() {
    switch (_repeatMode) {
      case PlayerRepeatMode.off:
        _repeatMode = PlayerRepeatMode.all;
        break;
      case PlayerRepeatMode.all:
        _repeatMode = PlayerRepeatMode.one;
        break;
      case PlayerRepeatMode.one:
        _repeatMode = PlayerRepeatMode.off;
        break;
    }
    repeatModeNotifier.value = _repeatMode;
    PreferencesService.instance.setRepeatMode(_repeatMode.name);
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    shuffleNotifier.value = _isShuffle;
    PreferencesService.instance.setShuffleEnabled(_isShuffle);
  }

  Future<void> toggleFavorite(AudioTrack track) async {
    final updatedFavorite = !track.isFavorite;
    await DatabaseService.instance.toggleFavoriteAudioTrack(track.id, updatedFavorite);

    if (_currentTrack?.id == track.id) {
      _currentTrack = _currentTrack!.copyWith(isFavorite: updatedFavorite);
      currentTrackNotifier.value = _currentTrack;
    }

    // Update in current playlist
    final index = _playlist.indexWhere((t) => t.id == track.id);
    if (index >= 0) {
      _playlist[index] = _playlist[index].copyWith(isFavorite: updatedFavorite);
      playlistNotifier.value = List.from(_playlist);
    }
  }

  void setQueue(List<AudioTrack> tracks) {
    _playlist = List.from(tracks);
    playlistNotifier.value = _playlist;
  }

  void dispose() {
    _player.dispose();
  }
}
