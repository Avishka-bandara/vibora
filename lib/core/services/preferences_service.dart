import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static PreferencesService? _instance;
  static SharedPreferences? _prefs;

  PreferencesService._();

  static PreferencesService get instance {
    _instance ??= PreferencesService._();
    return _instance!;
  }

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // Keys
  static const _kDefaultVideoQuality = 'pref_default_video_quality';
  static const _kDefaultAudioFormat = 'pref_default_audio_format';
  static const _kDefaultAudioBitrate = 'pref_default_audio_bitrate';
  static const _kNotificationsEnabled = 'pref_notifications_enabled';
  static const _kLastTrackId = 'pref_last_track_id';
  static const _kLastTrackPositionMs = 'pref_last_track_position_ms';
  static const _kRepeatMode = 'pref_repeat_mode';
  static const _kShuffleEnabled = 'pref_shuffle_enabled';
  static const _kPlaybackSpeed = 'pref_playback_speed';

  Future<String> getDefaultVideoQuality() async {
    final p = await prefs;
    return p.getString(_kDefaultVideoQuality) ?? '720p';
  }

  Future<void> setDefaultVideoQuality(String quality) async {
    final p = await prefs;
    await p.setString(_kDefaultVideoQuality, quality);
  }

  Future<String> getDefaultAudioFormat() async {
    final p = await prefs;
    return p.getString(_kDefaultAudioFormat) ?? 'MP3';
  }

  Future<void> setDefaultAudioFormat(String format) async {
    final p = await prefs;
    await p.setString(_kDefaultAudioFormat, format);
  }

  Future<int> getDefaultAudioBitrate() async {
    final p = await prefs;
    return p.getInt(_kDefaultAudioBitrate) ?? 320;
  }

  Future<void> setDefaultAudioBitrate(int bitrate) async {
    final p = await prefs;
    await p.setInt(_kDefaultAudioBitrate, bitrate);
  }

  Future<bool> getNotificationsEnabled() async {
    final p = await prefs;
    return p.getBool(_kNotificationsEnabled) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final p = await prefs;
    await p.setBool(_kNotificationsEnabled, enabled);
  }

  Future<String?> getLastTrackId() async {
    final p = await prefs;
    return p.getString(_kLastTrackId);
  }

  Future<void> setLastTrackId(String trackId) async {
    final p = await prefs;
    await p.setString(_kLastTrackId, trackId);
  }

  Future<int> getLastTrackPositionMs() async {
    final p = await prefs;
    return p.getInt(_kLastTrackPositionMs) ?? 0;
  }

  Future<void> setLastTrackPositionMs(int ms) async {
    final p = await prefs;
    await p.setInt(_kLastTrackPositionMs, ms);
  }

  Future<String> getRepeatMode() async {
    final p = await prefs;
    return p.getString(_kRepeatMode) ?? 'off';
  }

  Future<void> setRepeatMode(String mode) async {
    final p = await prefs;
    await p.setString(_kRepeatMode, mode);
  }

  Future<bool> getShuffleEnabled() async {
    final p = await prefs;
    return p.getBool(_kShuffleEnabled) ?? false;
  }

  Future<void> setShuffleEnabled(bool shuffle) async {
    final p = await prefs;
    await p.setBool(_kShuffleEnabled, shuffle);
  }

  Future<double> getPlaybackSpeed() async {
    final p = await prefs;
    return p.getDouble(_kPlaybackSpeed) ?? 1.0;
  }

  Future<void> setPlaybackSpeed(double speed) async {
    final p = await prefs;
    await p.setDouble(_kPlaybackSpeed, speed);
  }
}
