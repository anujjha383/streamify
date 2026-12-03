import 'package:flutter/foundation.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/song.dart';

/// Reads the songs already stored on the phone. No file is ever uploaded,
/// copied elsewhere or bundled with the app — this only lists and plays
/// what the Android media store already knows about on this device.
class LibraryService extends ChangeNotifier {
  final OnAudioQuery _query = OnAudioQuery();

  bool _permissionGranted = false;
  bool _loading = false;
  bool _permanentlyDenied = false;
  List<Song> _localSongs = [];

  bool get permissionGranted => _permissionGranted;
  bool get loading => _loading;
  bool get permanentlyDenied => _permanentlyDenied;
  List<Song> get localSongs => _localSongs;

  Future<void> requestAndLoad() async {
    _loading = true;
    notifyListeners();

    final status = await Permission.audio.status;
    PermissionStatus result = status;
    if (!status.isGranted) {
      result = await Permission.audio.request();
    }

    if (!result.isGranted) {
      // Older Android (<13) exposes media via storage permission instead.
      final storageResult = await Permission.storage.request();
      result = storageResult.isGranted ? storageResult : result;
    }

    _permissionGranted = result.isGranted;
    _permanentlyDenied = result.isPermanentlyDenied;

    if (_permissionGranted) {
      try {
        final songs = await _query.querySongs(
          sortType: SongSortType.DATE_ADDED,
          orderType: OrderType.DESC_OR_GREATER,
          uriType: UriType.EXTERNAL,
          ignoreCase: true,
        );
        _localSongs = songs
            .where((s) => s.isMusic ?? true)
            .map((s) => Song(
                  id: 'local_${s.id}',
                  title: s.title,
                  artist: (s.artist == null || s.artist == '<unknown>')
                      ? 'Unknown artist'
                      : s.artist!,
                  album: s.album ?? 'Unknown album',
                  artworkUrl: '',
                  audioUrl: s.uri ?? '',
                  isLocal: true,
                  localId: s.id,
                ))
            .where((s) => s.audioUrl.isNotEmpty)
            .toList();
      } catch (e) {
        debugPrint('Library scan error: $e');
        _localSongs = [];
      }
    }

    _loading = false;
    notifyListeners();
  }

  OnAudioQuery get queryEngine => _query;
}
