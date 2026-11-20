import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../constants/app_constants.dart';
import '../../features/downloader/models/download_item.dart';
import '../../features/converter/models/conversion_item.dart';
import '../../features/music_player/models/audio_track.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static Database? _database;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: (db, version) async {
        // Downloads table
        await db.execute('''
          CREATE TABLE downloads (
            id TEXT PRIMARY KEY,
            url TEXT NOT NULL,
            title TEXT NOT NULL,
            media_type TEXT NOT NULL,
            quality TEXT NOT NULL,
            file_path TEXT NOT NULL,
            file_size INTEGER NOT NULL,
            downloaded_bytes INTEGER NOT NULL,
            status TEXT NOT NULL,
            thumbnail_path TEXT,
            duration_seconds INTEGER,
            created_at TEXT NOT NULL,
            completed_at TEXT,
            error_message TEXT
          )
        ''');

        // Conversions table
        await db.execute('''
          CREATE TABLE conversion_history (
            id TEXT PRIMARY KEY,
            source_file_path TEXT NOT NULL,
            source_title TEXT NOT NULL,
            target_file_path TEXT NOT NULL,
            output_format TEXT NOT NULL,
            bitrate INTEGER NOT NULL,
            status TEXT NOT NULL,
            progress REAL NOT NULL,
            file_size INTEGER,
            duration_seconds INTEGER,
            created_at TEXT NOT NULL,
            error_message TEXT
          )
        ''');

        // Audio Library & Favorites table
        await db.execute('''
          CREATE TABLE audio_tracks (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            artist TEXT NOT NULL,
            album TEXT NOT NULL,
            file_path TEXT NOT NULL,
            duration_ms INTEGER NOT NULL,
            file_size INTEGER NOT NULL,
            artwork_path TEXT,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            date_added TEXT NOT NULL,
            format TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ===================== DOWNLOADS CRUD =====================

  Future<void> insertDownload(DownloadItem item) async {
    final db = await database;
    await db.insert(
      'downloads',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateDownload(DownloadItem item) async {
    final db = await database;
    await db.update(
      'downloads',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteDownload(String id) async {
    final db = await database;
    await db.delete('downloads', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<DownloadItem>> getAllDownloads({String? mediaType}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps;
    if (mediaType != null) {
      maps = await db.query(
        'downloads',
        where: 'media_type = ?',
        whereArgs: [mediaType],
        orderBy: 'created_at DESC',
      );
    } else {
      maps = await db.query('downloads', orderBy: 'created_at DESC');
    }
    return maps.map((map) => DownloadItem.fromMap(map)).toList();
  }

  // ===================== CONVERSIONS CRUD =====================

  Future<void> insertConversion(ConversionItem item) async {
    final db = await database;
    await db.insert(
      'conversion_history',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateConversion(ConversionItem item) async {
    final db = await database;
    await db.update(
      'conversion_history',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<List<ConversionItem>> getAllConversions() async {
    final db = await database;
    final maps = await db.query('conversion_history', orderBy: 'created_at DESC');
    return maps.map((map) => ConversionItem.fromMap(map)).toList();
  }

  // ===================== AUDIO TRACKS CRUD =====================

  Future<void> insertAudioTrack(AudioTrack track) async {
    final db = await database;
    await db.insert(
      'audio_tracks',
      track.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertAllAudioTracks(List<AudioTrack> tracks) async {
    final db = await database;
    final batch = db.batch();
    for (final track in tracks) {
      batch.insert(
        'audio_tracks',
        track.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> toggleFavoriteAudioTrack(String id, bool isFavorite) async {
    final db = await database;
    await db.update(
      'audio_tracks',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAudioTrack(String id) async {
    final db = await database;
    await db.delete('audio_tracks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<AudioTrack>> getAllAudioTracks() async {
    final db = await database;
    final maps = await db.query('audio_tracks', orderBy: 'date_added DESC');
    return maps.map((map) => AudioTrack.fromMap(map)).toList();
  }

  Future<List<AudioTrack>> getFavoriteAudioTracks() async {
    final db = await database;
    final maps = await db.query(
      'audio_tracks',
      where: 'is_favorite = 1',
      orderBy: 'date_added DESC',
    );
    return maps.map((map) => AudioTrack.fromMap(map)).toList();
  }
}
