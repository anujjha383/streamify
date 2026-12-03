import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';
import '../models/song.dart';
import '../data/sample_songs.dart';

enum RepeatMode { off, all, one }

/// Wraps just_audio with Spotify-like queue, shuffle, repeat and like state.
/// This is the real playback engine — every control in the UI calls into it.
class AudioPlayerService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  List<Song> _queue = [];
  int _currentIndex = -1;
  bool _shuffle = false;
  RepeatMode _repeatMode = RepeatMode.off;
  final Set<String> _likedSongIds = {};

  AudioPlayerService() {
    _player.playerStateStream.listen((state) {
      notifyListeners();
      if (state.processingState == ProcessingState.completed) {
        _onTrackCompleted();
      }
    });
    _player.positionStream.listen((_) => notifyListeners());
    _player.durationStream.listen((_) => notifyListeners());
  }

  // ---- Getters ----
  Song? get currentSong =>
      (_currentIndex >= 0 && _currentIndex < _queue.length)
          ? _queue[_currentIndex]
          : null;
  bool get isPlaying => _player.playing;
  bool get isBuffering =>
      _player.processingState == ProcessingState.loading ||
      _player.processingState == ProcessingState.buffering;
  Duration get position => _player.position;
  Duration get duration => _player.duration ?? Duration.zero;
  double get volume => _player.volume;
  bool get shuffleEnabled => _shuffle;
  RepeatMode get repeatMode => _repeatMode;
  List<Song> get queue => _queue;
  bool isLiked(String songId) => _likedSongIds.contains(songId);

  // ---- Queue control ----
  Future<void> playQueue(List<Song> songs, {int startIndex = 0}) async {
    _queue = List.of(songs);
    _currentIndex = startIndex;
    await _loadAndPlayCurrent();
  }

  Future<void> playSingle(Song song, {List<Song>? context}) async {
    final list = context ?? [song];
    final idx = list.indexWhere((s) => s.id == song.id);
    await playQueue(list, startIndex: idx >= 0 ? idx : 0);
  }

  Future<void> _loadAndPlayCurrent() async {
    final song = currentSong;
    if (song == null) return;
    try {
      await _player.setUrl(song.audioUrl);
      await _player.play();
    } catch (e) {
      debugPrint('Playback error for ${song.title}: $e');
    }
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (currentSong == null) return;
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> setVolume(double value) async {
    await _player.setVolume(value.clamp(0.0, 1.0));
    notifyListeners();
  }

  Future<void> playNext() async {
    if (_queue.isEmpty) return;
    if (_shuffle) {
      _currentIndex = _randomIndexExcluding(_currentIndex);
    } else if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
    } else if (_repeatMode == RepeatMode.all) {
      _currentIndex = 0;
    } else {
      return;
    }
    await _loadAndPlayCurrent();
  }

  Future<void> playPrevious() async {
    if (_queue.isEmpty) return;
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    if (_shuffle) {
      _currentIndex = _randomIndexExcluding(_currentIndex);
    } else if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      _currentIndex = _repeatMode == RepeatMode.all ? _queue.length - 1 : 0;
    }
    await _loadAndPlayCurrent();
  }

  void _onTrackCompleted() {
    if (_repeatMode == RepeatMode.one) {
      _player.seek(Duration.zero);
      _player.play();
    } else {
      playNext();
    }
  }

  int _randomIndexExcluding(int exclude) {
    if (_queue.length <= 1) return 0;
    final rand = (DateTime.now().millisecondsSinceEpoch % _queue.length);
    return rand == exclude ? (rand + 1) % _queue.length : rand;
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void cycleRepeatMode() {
    _repeatMode = RepeatMode.values[(_repeatMode.index + 1) % RepeatMode.values.length];
    notifyListeners();
  }

  void toggleLike(String songId) {
    if (_likedSongIds.contains(songId)) {
      _likedSongIds.remove(songId);
    } else {
      _likedSongIds.add(songId);
    }
    notifyListeners();
  }

  List<Song> get likedSongs =>
      sampleSongs.where((s) => _likedSongIds.contains(s.id)).toList();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
