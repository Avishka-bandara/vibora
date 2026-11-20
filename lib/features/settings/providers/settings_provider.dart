import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/services/storage_service.dart';

class SettingsState {
  final String defaultVideoQuality;
  final String defaultAudioFormat;
  final int defaultAudioBitrate;
  final bool notificationsEnabled;
  final int totalStorageBytes;

  const SettingsState({
    this.defaultVideoQuality = '720p',
    this.defaultAudioFormat = 'MP3',
    this.defaultAudioBitrate = 320,
    this.notificationsEnabled = true,
    this.totalStorageBytes = 0,
  });

  SettingsState copyWith({
    String? defaultVideoQuality,
    String? defaultAudioFormat,
    int? defaultAudioBitrate,
    bool? notificationsEnabled,
    int? totalStorageBytes,
  }) {
    return SettingsState(
      defaultVideoQuality: defaultVideoQuality ?? this.defaultVideoQuality,
      defaultAudioFormat: defaultAudioFormat ?? this.defaultAudioFormat,
      defaultAudioBitrate: defaultAudioBitrate ?? this.defaultAudioBitrate,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      totalStorageBytes: totalStorageBytes ?? this.totalStorageBytes,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final PreferencesService _prefs;

  SettingsNotifier(this._prefs) : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final vQual = await _prefs.getDefaultVideoQuality();
    final aFormat = await _prefs.getDefaultAudioFormat();
    final aBitrate = await _prefs.getDefaultAudioBitrate();
    final notifs = await _prefs.getNotificationsEnabled();
    final storage = await StorageService.instance.getTotalDownloadedBytes();

    state = state.copyWith(
      defaultVideoQuality: vQual,
      defaultAudioFormat: aFormat,
      defaultAudioBitrate: aBitrate,
      notificationsEnabled: notifs,
      totalStorageBytes: storage,
    );
  }

  Future<void> setDefaultVideoQuality(String quality) async {
    await _prefs.setDefaultVideoQuality(quality);
    state = state.copyWith(defaultVideoQuality: quality);
  }

  Future<void> setDefaultAudioFormat(String format) async {
    await _prefs.setDefaultAudioFormat(format);
    state = state.copyWith(defaultAudioFormat: format);
  }

  Future<void> setDefaultAudioBitrate(int bitrate) async {
    await _prefs.setDefaultAudioBitrate(bitrate);
    state = state.copyWith(defaultAudioBitrate: bitrate);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setNotificationsEnabled(enabled);
    state = state.copyWith(notificationsEnabled: enabled);
  }

  Future<void> refreshStorage() async {
    final storage = await StorageService.instance.getTotalDownloadedBytes();
    state = state.copyWith(totalStorageBytes: storage);
  }
}

final settingsServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService.instance;
});

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final prefs = ref.watch(settingsServiceProvider);
  return SettingsNotifier(prefs);
});
