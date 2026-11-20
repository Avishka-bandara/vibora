import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../downloader/models/download_item.dart';
import '../../music_player/models/audio_track.dart';
import '../../../core/database/database_service.dart';
import '../../../core/services/storage_service.dart';

enum MediaCategory {
  videos,
  audio,
}

enum MediaSortOrder {
  dateDesc,
  dateAsc,
  sizeDesc,
  sizeAsc,
  nameAsc,
}

class DownloadsState {
  final List<DownloadItem> videos;
  final List<AudioTrack> audios;
  final bool isLoading;
  final MediaCategory currentCategory;
  final MediaSortOrder sortOrder;
  final String searchQuery;

  const DownloadsState({
    this.videos = const [],
    this.audios = const [],
    this.isLoading = false,
    this.currentCategory = MediaCategory.videos,
    this.sortOrder = MediaSortOrder.dateDesc,
    this.searchQuery = '',
  });

  int get totalVideoBytes => videos.fold(0, (sum, v) => sum + v.fileSize);
  int get totalAudioBytes => audios.fold(0, (sum, a) => sum + a.fileSize);

  List<DownloadItem> get filteredVideos {
    var list = List<DownloadItem>.from(videos);
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((v) => v.title.toLowerCase().contains(q)).toList();
    }
    list.sort((a, b) {
      switch (sortOrder) {
        case MediaSortOrder.dateDesc:
          return b.createdAt.compareTo(a.createdAt);
        case MediaSortOrder.dateAsc:
          return a.createdAt.compareTo(b.createdAt);
        case MediaSortOrder.sizeDesc:
          return b.fileSize.compareTo(a.fileSize);
        case MediaSortOrder.sizeAsc:
          return a.fileSize.compareTo(b.fileSize);
        case MediaSortOrder.nameAsc:
          return a.title.compareTo(b.title);
      }
    });
    return list;
  }

  List<AudioTrack> get filteredAudios {
    var list = List<AudioTrack>.from(audios);
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((a) => a.title.toLowerCase().contains(q) || a.artist.toLowerCase().contains(q)).toList();
    }
    list.sort((a, b) {
      switch (sortOrder) {
        case MediaSortOrder.dateDesc:
          return b.dateAdded.compareTo(a.dateAdded);
        case MediaSortOrder.dateAsc:
          return a.dateAdded.compareTo(b.dateAdded);
        case MediaSortOrder.sizeDesc:
          return b.fileSize.compareTo(a.fileSize);
        case MediaSortOrder.sizeAsc:
          return a.fileSize.compareTo(b.fileSize);
        case MediaSortOrder.nameAsc:
          return a.title.compareTo(b.title);
      }
    });
    return list;
  }

  DownloadsState copyWith({
    List<DownloadItem>? videos,
    List<AudioTrack>? audios,
    bool? isLoading,
    MediaCategory? currentCategory,
    MediaSortOrder? sortOrder,
    String? searchQuery,
  }) {
    return DownloadsState(
      videos: videos ?? this.videos,
      audios: audios ?? this.audios,
      isLoading: isLoading ?? this.isLoading,
      currentCategory: currentCategory ?? this.currentCategory,
      sortOrder: sortOrder ?? this.sortOrder,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class DownloadsNotifier extends StateNotifier<DownloadsState> {
  DownloadsNotifier() : super(const DownloadsState()) {
    loadDownloadedMedia();
  }

  Future<void> loadDownloadedMedia() async {
    state = state.copyWith(isLoading: true);
    final allDownloads = await DatabaseService.instance.getAllDownloads();
    final completedVideos = allDownloads.where((d) => d.isCompleted && d.mediaType == 'video').toList();

    final allAudios = await DatabaseService.instance.getAllAudioTracks();

    state = state.copyWith(
      videos: completedVideos,
      audios: allAudios,
      isLoading: false,
    );
  }

  void setCategory(MediaCategory category) {
    state = state.copyWith(currentCategory: category);
  }

  void setSortOrder(MediaSortOrder sortOrder) {
    state = state.copyWith(sortOrder: sortOrder);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> deleteVideo(DownloadItem video) async {
    await StorageService.instance.deleteFile(video.filePath);
    await DatabaseService.instance.deleteDownload(video.id);
    state = state.copyWith(videos: state.videos.where((v) => v.id != video.id).toList());
  }

  Future<void> deleteAudio(AudioTrack audio) async {
    await StorageService.instance.deleteFile(audio.filePath);
    await DatabaseService.instance.deleteAudioTrack(audio.id);
    state = state.copyWith(audios: state.audios.where((a) => a.id != audio.id).toList());
  }

  Future<void> toggleAudioFavorite(AudioTrack audio) async {
    final updatedFav = !audio.isFavorite;
    await DatabaseService.instance.toggleFavoriteAudioTrack(audio.id, updatedFav);
    final updatedList = state.audios.map((a) {
      if (a.id == audio.id) {
        return a.copyWith(isFavorite: updatedFav);
      }
      return a;
    }).toList();
    state = state.copyWith(audios: updatedList);
  }
}

final downloadsProvider = StateNotifierProvider<DownloadsNotifier, DownloadsState>((ref) {
  return DownloadsNotifier();
});
