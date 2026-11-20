import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants/app_constants.dart';

class NotificationService {
  static NotificationService? _instance;
  NotificationService._();

  static NotificationService get instance {
    _instance ??= NotificationService._();
    return _instance!;
  }

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open notification',
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
    );

    try {
      await _notificationsPlugin.initialize(initSettings);
      _isInitialized = true;
    } catch (_) {
      // In testing or desktop environments without native notification server
    }
  }

  Future<void> showDownloadProgress({
    required int id,
    required String title,
    required int progress, // 0 to 100
    required String speed,
  }) async {
    if (!_isInitialized) return;

    final androidDetails = AndroidNotificationDetails(
      AppConstants.downloadChannelId,
      AppConstants.downloadChannelName,
      channelDescription: AppConstants.downloadChannelDesc,
      importance: Importance.low,
      priority: Priority.low,
      showProgress: true,
      maxProgress: 100,
      progress: progress,
      onlyAlertOnce: true,
      ongoing: true,
      autoCancel: false,
    );

    final details = NotificationDetails(android: androidDetails);

    try {
      await _notificationsPlugin.show(
        id,
        'Downloading: $title',
        '$progress% • $speed',
        details,
      );
    } catch (_) {}
  }

  Future<void> showDownloadComplete({
    required int id,
    required String title,
  }) async {
    if (!_isInitialized) return;

    final androidDetails = AndroidNotificationDetails(
      AppConstants.downloadChannelId,
      AppConstants.downloadChannelName,
      channelDescription: AppConstants.downloadChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      ongoing: false,
      autoCancel: true,
    );

    final details = NotificationDetails(android: androidDetails);

    try {
      await _notificationsPlugin.show(
        id,
        'Download Complete',
        '$title is ready to play',
        details,
      );
    } catch (_) {}
  }

  Future<void> showDownloadFailed({
    required int id,
    required String title,
    required String reason,
  }) async {
    if (!_isInitialized) return;

    final androidDetails = AndroidNotificationDetails(
      AppConstants.downloadChannelId,
      AppConstants.downloadChannelName,
      channelDescription: AppConstants.downloadChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      ongoing: false,
      autoCancel: true,
    );

    final details = NotificationDetails(android: androidDetails);

    try {
      await _notificationsPlugin.show(
        id,
        'Download Failed',
        '$title: $reason',
        details,
      );
    } catch (_) {}
  }

  Future<void> showConversionProgress({
    required int id,
    required String title,
    required int progress,
  }) async {
    if (!_isInitialized) return;

    final androidDetails = AndroidNotificationDetails(
      AppConstants.conversionChannelId,
      AppConstants.conversionChannelName,
      channelDescription: AppConstants.conversionChannelDesc,
      importance: Importance.low,
      priority: Priority.low,
      showProgress: true,
      maxProgress: 100,
      progress: progress,
      onlyAlertOnce: true,
      ongoing: true,
      autoCancel: false,
    );

    final details = NotificationDetails(android: androidDetails);

    try {
      await _notificationsPlugin.show(
        id,
        'Converting Audio: $title',
        'Extracting audio stream... $progress%',
        details,
      );
    } catch (_) {}
  }

  Future<void> showConversionComplete({
    required int id,
    required String title,
  }) async {
    if (!_isInitialized) return;

    final androidDetails = AndroidNotificationDetails(
      AppConstants.conversionChannelId,
      AppConstants.conversionChannelName,
      channelDescription: AppConstants.conversionChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      ongoing: false,
      autoCancel: true,
    );

    final details = NotificationDetails(android: androidDetails);

    try {
      await _notificationsPlugin.show(
        id,
        'Conversion Complete',
        '$title has been saved to your Music Library',
        details,
      );
    } catch (_) {}
  }

  Future<void> cancel(int id) async {
    try {
      await _notificationsPlugin.cancel(id);
    } catch (_) {}
  }
}
