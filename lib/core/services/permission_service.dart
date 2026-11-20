import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static PermissionService? _instance;
  PermissionService._();

  static PermissionService get instance {
    _instance ??= PermissionService._();
    return _instance!;
  }

  Future<bool> requestStorageAndMediaPermissions() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return true; // Desktop / Web doesn't need runtime permission popup
    }

    if (Platform.isAndroid) {
      // Android 13+ (API 33+) uses granular permissions
      final audioStatus = await Permission.audio.request();
      final videoStatus = await Permission.videos.request();

      if (audioStatus.isGranted || videoStatus.isGranted) {
        return true;
      }

      // Fallback for Android 12 and below
      final storageStatus = await Permission.storage.request();
      return storageStatus.isGranted;
    }

    return true;
  }

  Future<bool> requestNotificationPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    return true;
  }

  Future<bool> hasStoragePermission() async {
    if (!Platform.isAndroid) return true;
    final audio = await Permission.audio.status;
    final videos = await Permission.videos.status;
    final storage = await Permission.storage.status;
    return audio.isGranted || videos.isGranted || storage.isGranted;
  }
}
