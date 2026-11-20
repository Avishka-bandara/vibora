import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class StorageService {
  static StorageService? _instance;
  StorageService._();

  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }

  Future<Directory> get baseDirectory async {
    try {
      if (Platform.isAndroid) {
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) return externalDir;
      }
      return await getApplicationDocumentsDirectory();
    } catch (_) {
      return await getApplicationDocumentsDirectory();
    }
  }

  Future<Directory> get videosDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'Vibora', 'Videos'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> get audioDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'Vibora', 'Audio'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> get thumbnailsDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'Vibora', 'Thumbnails'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> generateVideoFilePath(String title, String extension) async {
    final dir = await videosDirectory;
    final sanitized = _sanitizeFileName(title);
    final ext = extension.replaceAll('.', '');
    return p.join(dir.path, '$sanitized.$ext');
  }

  Future<String> generateAudioFilePath(String title, String extension) async {
    final dir = await audioDirectory;
    final sanitized = _sanitizeFileName(title);
    final ext = extension.toLowerCase().replaceAll('.', '');
    return p.join(dir.path, '$sanitized.$ext');
  }

  String _sanitizeFileName(String name) {
    // Replace characters not allowed in file names
    final cleaned = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
    if (cleaned.isEmpty) {
      return 'vibora_${DateTime.now().millisecondsSinceEpoch}';
    }
    return cleaned.length > 60 ? cleaned.substring(0, 60) : cleaned;
  }

  Future<bool> fileExists(String path) async {
    return await File(path).exists();
  }

  Future<int> getFileSize(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.length();
      }
    } catch (_) {}
    return 0;
  }

  Future<bool> deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<int> getTotalDownloadedBytes() async {
    int total = 0;
    try {
      final vDir = await videosDirectory;
      final aDir = await audioDirectory;

      for (final entity in vDir.listSync(recursive: true)) {
        if (entity is File) {
          total += entity.lengthSync();
        }
      }
      for (final entity in aDir.listSync(recursive: true)) {
        if (entity is File) {
          total += entity.lengthSync();
        }
      }
    } catch (_) {}
    return total;
  }
}
