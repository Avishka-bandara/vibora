/// Centralized application constants for Vibora
class AppConstants {
  AppConstants._();

  static const String appName = 'Vibora';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Modern Video Downloader & Music Player';

  // Storage Folders
  static const String videoFolderName = 'Vibora/Videos';
  static const String audioFolderName = 'Vibora/Audio';
  static const String thumbnailsFolderName = 'Vibora/Thumbnails';

  // Video Resolutions
  static const List<String> videoResolutions = [
    '360p',
    '480p',
    '720p',
    '1080p',
  ];

  // Audio Formats
  static const List<String> supportedAudioFormats = [
    'MP3',
    'AAC',
    'M4A',
    'WAV',
    'FLAC',
  ];

  // MP3 Bitrates (kbps)
  static const List<int> mp3Bitrates = [
    128,
    192,
    256,
    320,
  ];

  // AAC / M4A Bitrates (kbps)
  static const List<int> aacBitrates = [
    128,
    192,
    256,
    320,
  ];

  // Database
  static const String dbName = 'vibora_media.db';
  static const int dbVersion = 1;

  // Notification Channel IDs
  static const String downloadChannelId = 'vibora_downloads';
  static const String downloadChannelName = 'Media Downloads';
  static const String downloadChannelDesc = 'Progress and notifications for video and audio downloads';

  static const String conversionChannelId = 'vibora_conversions';
  static const String conversionChannelName = 'Media Conversions';
  static const String conversionChannelDesc = 'Progress and notifications for audio conversion tasks';

  // Playback speeds
  static const List<double> playbackSpeeds = [
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    2.0,
  ];

  // Compliance notice
  static const String copyrightNotice =
      'Please ensure you have the proper rights or permission from the copyright owner before downloading or converting any media. Vibora respects intellectual property rights and DRM protections.';
}
