import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../music_player/models/audio_track.dart';
import '../services/media_scanner_service.dart';
import '../../../core/database/database_service.dart';

enum LibraryTab {
  songs,
  albums,
  artists,
  folders,
  favorites,
}

enum LibrarySort {
  dateAdded,
  title,
  artist,
  duration,
}

class LibraryState {
  final List<AudioTrack> tracks;
  final bool isLoading;
  final String searchQuery;
  final LibraryTab currentTab;
  final LibrarySort sortBy;
  final bool isAscending;

  const LibraryState({
    this.tracks = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.currentTab = LibraryTab.songs,
    this.sortBy = LibrarySort.dateAdded,
    this.isAscending = false,
  });

  List<AudioTrack> get filteredTracks {
    var result = List<AudioTrack>.from(tracks);

    // Apply tab filter
    if (currentTab == LibraryTab.favorites) {
      result = result.where((t) => t.isFavorite).toList();
    }

    // Apply search query
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(q) ||
              t.artist.toLowerCase().contains(q) ||
              t.album.toLowerCase().contains(q))
          .toList();
    }

    // Apply sorting
    result.sort((a, b) {
      int comparison = 0;
      switch (sortBy) {
        case LibrarySort.title:
          comparison = a.title.compareTo(b.title);
          break;
        case LibrarySort.artist:
          comparison = a.artist.compareTo(b.artist);
          break;
        case LibrarySort.duration:
          comparison = a.duration.compareTo(b.duration);
          break;
        case LibrarySort.dateAdded:
          comparison = a.dateAdded.compareTo(b.dateAdded);
          break;
      }
      return isAscending ? comparison : -comparison;
    });

    return result;
  }

  Map<String, List<AudioTrack>> get albums {
    final map = <String, List<AudioTrack>>{};
    for (final track in tracks) {
      map.putIfAbsent(track.album, () => []).add(track);
    }
    return map;
  }

  Map<String, List<AudioTrack>> get artists {
    final map = <String, List<AudioTrack>>{};
    for (final track in tracks) {
      map.putIfAbsent(track.artist, () => []).add(track);
    }
    return map;
  }

  LibraryState copyWith({
    List<AudioTrack>? tracks,
    bool? isLoading,
    String? searchQuery,
    LibraryTab? currentTab,
    LibrarySort? sortBy,
    bool? isAscending,
  }) {
    return LibraryState(
      tracks: tracks ?? this.tracks,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      currentTab: currentTab ?? this.currentTab,
      sortBy: sortBy ?? this.sortBy,
      isAscending: isAscending ?? this.isAscending,
    );
  }
}

class LibraryNotifier extends StateNotifier<LibraryState> {
  final MediaScannerService _scannerService;

  LibraryNotifier(this._scannerService) : super(const LibraryState()) {
    scanTracks();
  }

  Future<void> scanTracks() async {
    state = state.copyWith(isLoading: true);
    final list = await _scannerService.scanForAudioFiles();
    state = state.copyWith(tracks: list, isLoading: false);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setTab(LibraryTab tab) {
    state = state.copyWith(currentTab: tab);
  }

  void setSort(LibrarySort sort) {
    if (state.sortBy == sort) {
      state = state.copyWith(isAscending: !state.isAscending);
    } else {
      state = state.copyWith(sortBy: sort, isAscending: true);
    }
  }

  Future<void> toggleFavorite(AudioTrack track) async {
    final updatedFav = !track.isFavorite;
    await DatabaseService.instance.toggleFavoriteAudioTrack(track.id, updatedFav);

    final updatedList = state.tracks.map((t) {
      if (t.id == track.id) {
        return t.copyWith(isFavorite: updatedFav);
      }
      return t;
    }).toList();

    state = state.copyWith(tracks: updatedList);
  }

  Future<void> deleteTrack(String id) async {
    await DatabaseService.instance.deleteAudioTrack(id);
    state = state.copyWith(tracks: state.tracks.where((t) => t.id != id).toList());
  }
}

final mediaScannerServiceProvider = Provider<MediaScannerService>((ref) {
  return MediaScannerService.instance;
});

final libraryProvider = StateNotifierProvider<LibraryNotifier, LibraryState>((ref) {
  final scanner = ref.watch(mediaScannerServiceProvider);
  return LibraryNotifier(scanner);
});
