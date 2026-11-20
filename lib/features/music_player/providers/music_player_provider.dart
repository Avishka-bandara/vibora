import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/audio_track.dart';
import '../services/audio_player_service.dart';

class MusicPlayerState {
  final AudioTrack? currentTrack;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final double speed;
  final PlayerRepeatMode repeatMode;
  final bool isShuffle;
  final List<AudioTrack> playlist;
  final bool isLoading;

  const MusicPlayerState({
    this.currentTrack,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.repeatMode = PlayerRepeatMode.off,
    this.isShuffle = false,
    this.playlist = const [],
    this.isLoading = false,
  });

  double get progress {
    if (duration.inMilliseconds <= 0) return 0.0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  MusicPlayerState copyWith({
    AudioTrack? currentTrack,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    double? speed,
    PlayerRepeatMode? repeatMode,
    bool? isShuffle,
    List<AudioTrack>? playlist,
    bool? isLoading,
  }) {
    return MusicPlayerState(
      currentTrack: currentTrack ?? this.currentTrack,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      repeatMode: repeatMode ?? this.repeatMode,
      isShuffle: isShuffle ?? this.isShuffle,
      playlist: playlist ?? this.playlist,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class MusicPlayerNotifier extends StateNotifier<MusicPlayerState> {
  final AudioPlayerService _service;

  MusicPlayerNotifier(this._service) : super(const MusicPlayerState()) {
    _listenToService();
  }

  void _listenToService() {
    _service.currentTrackNotifier.addListener(() {
      state = state.copyWith(currentTrack: _service.currentTrackNotifier.value);
    });

    _service.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
    });

    _service.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _service.durationStream.listen((dur) {
      state = state.copyWith(duration: dur ?? Duration.zero);
    });

    _service.repeatModeNotifier.addListener(() {
      state = state.copyWith(repeatMode: _service.repeatModeNotifier.value);
    });

    _service.shuffleNotifier.addListener(() {
      state = state.copyWith(isShuffle: _service.shuffleNotifier.value);
    });

    _service.speedNotifier.addListener(() {
      state = state.copyWith(speed: _service.speedNotifier.value);
    });

    _service.playlistNotifier.addListener(() {
      state = state.copyWith(playlist: _service.playlistNotifier.value);
    });
  }

  Future<void> playTrack(AudioTrack track, {List<AudioTrack>? playlist, int? index}) async {
    state = state.copyWith(isLoading: true);
    await _service.playTrack(track, playlist: playlist, index: index);
    state = state.copyWith(isLoading: false);
  }

  Future<void> playPause() async {
    await _service.playPause();
  }

  Future<void> pause() async {
    await _service.pause();
  }

  Future<void> resume() async {
    await _service.resume();
  }

  Future<void> next() async {
    await _service.next();
  }

  Future<void> previous() async {
    await _service.previous();
  }

  Future<void> seek(Duration position) async {
    await _service.seek(position);
  }

  Future<void> seekForward([int seconds = 10]) async {
    await _service.seekForward(seconds);
  }

  Future<void> seekBackward([int seconds = 10]) async {
    await _service.seekBackward(seconds);
  }

  Future<void> setSpeed(double speed) async {
    await _service.setSpeed(speed);
  }

  void toggleRepeat() {
    _service.toggleRepeat();
  }

  void toggleShuffle() {
    _service.toggleShuffle();
  }

  Future<void> toggleFavorite(AudioTrack track) async {
    await _service.toggleFavorite(track);
  }
}

final musicPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  return AudioPlayerService.instance;
});

final musicPlayerProvider = StateNotifierProvider<MusicPlayerNotifier, MusicPlayerState>((ref) {
  final service = ref.watch(musicPlayerServiceProvider);
  return MusicPlayerNotifier(service);
});
