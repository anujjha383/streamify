import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:flutter/foundation.dart';
import '../models/song.dart';
import 'stats_service.dart';

enum RepeatMode { off, all, one }

/// Real playback engine. Single AudioPlayer driven by a ConcatenatingAudioSource
/// for the queue (gives genuine gapless transitions between tracks), plus a
/// second, transient player used only to overlap audio for a few seconds when
/// crossfade is switched on. Also feeds every play/skip/listen-time event to
/// StatsService so "Made for you" has real on-device data to work from.
class AudioPlayerService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  AudioPlayer? _fadePlayer;

  List<Song> _queue = [];
  int _currentIndex = -1;
  bool _shuffle = false;
  RepeatMode _repeatMode = RepeatMode.off;
  StatsService? _stats;

  bool crossfadeEnabled = false;
  int crossfadeSeconds = 6;
  bool _crossfadeTriggered = false;
  bool _crossfading = false;

  Timer? _listenTicker;
  int _secondsSinceLastRecord = 0;

  Timer? _sleepTimer;
  Duration? _sleepTimerRemaining;
  Timer? _sleepTimerTick;

  AudioPlayerService() {
    _player.playerStateStream.listen((state) {
      notifyListeners();
      if (state.processingState == ProcessingState.completed && !_crossfading) {
        _onTrackCompleted();
      }
    });
    _player.positionStream.listen((pos) {
      notifyListeners();
      _maybeStartCrossfade(pos);
    });
    _player.durationStream.listen((_) => notifyListeners());
    _player.currentIndexStream.listen((index) {
      if (index != null && index != _currentIndex && index < _queue.length) {
        _currentIndex = index;
        _crossfadeTriggered = false;
        _flushListenSeconds();
        _recordPlayForCurrent();
        notifyListeners();
      }
    });

    _listenTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isPlaying) {
        _secondsSinceLastRecord += 1;
        if (_secondsSinceLastRecord >= 10) {
          _flushListenSeconds();
        }
      }
    });
  }

  void attachStats(StatsService stats) {
    _stats = stats;
  }

  void _recordPlayForCurrent() {
    final song = currentSong;
    if (song == null || _stats == null) return;
    _stats!.recordPlay(song.id, song.title, song.artist);
  }

  void _flushListenSeconds() {
    final song = currentSong;
    if (song != null && _stats != null && _secondsSinceLastRecord > 0) {
      _stats!.recordListenSeconds(
          song.id, song.title, song.artist, _secondsSinceLastRecord);
    }
    _secondsSinceLastRecord = 0;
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
  int get currentIndex => _currentIndex;
  int? get androidAudioSessionId => _player.androidAudioSessionId;
  Duration? get sleepTimerRemaining => _sleepTimerRemaining;

  bool isLiked(String songId) => _stats?.isLiked(songId) ?? false;

  AudioSource _toSource(Song song) => AudioSource.uri(
        Uri.parse(song.audioUrl),
        tag: MediaItem(
          id: song.id,
          title: song.title,
          artist: song.artist,
          album: song.album,
          artUri: song.artworkUrl.isNotEmpty ? Uri.parse(song.artworkUrl) : null,
        ),
      );

  // ---- Queue control ----
  Future<void> playQueue(List<Song> songs, {int startIndex = 0}) async {
    if (songs.isEmpty) return;
    _flushListenSeconds();
    _queue = List.of(songs);
    _currentIndex = startIndex;
    _crossfadeTriggered = false;
    try {
      final source = ConcatenatingAudioSource(
        children: _queue.map(_toSource).toList(),
      );
      await _player.setAudioSource(source, initialIndex: startIndex);
      await _player.play();
      _recordPlayForCurrent();
    } catch (e) {
      debugPrint('playQueue error: $e');
    }
    notifyListeners();
  }

  Future<void> playSingle(Song song, {List<Song>? context}) async {
    final list = context ?? [song];
    final idx = list.indexWhere((s) => s.id == song.id);
    await playQueue(list, startIndex: idx >= 0 ? idx : 0);
  }

  Future<void> addToQueue(Song song) async {
    if (_queue.isEmpty) {
      await playSingle(song);
      return;
    }
    _queue.add(song);
    try {
      final source = _player.audioSource;
      if (source is ConcatenatingAudioSource) {
        await source.add(_toSource(song));
      }
    } catch (e) {
      debugPrint('addToQueue error: $e');
    }
    notifyListeners();
  }

  Future<void> removeFromQueue(int index) async {
    if (index < 0 || index >= _queue.length || index == _currentIndex) return;
    _queue.removeAt(index);
    try {
      final source = _player.audioSource;
      if (source is ConcatenatingAudioSource) {
        await source.removeAt(index);
      }
    } catch (e) {
      debugPrint('removeFromQueue error: $e');
    }
    if (index < _currentIndex) _currentIndex -= 1;
    notifyListeners();
  }

  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;
    final song = _queue.removeAt(oldIndex);
    _queue.insert(newIndex, song);
    try {
      final source = _player.audioSource;
      if (source is ConcatenatingAudioSource) {
        await source.move(oldIndex, newIndex);
      }
    } catch (e) {
      debugPrint('reorderQueue error: $e');
    }
    if (oldIndex == _currentIndex) {
      _currentIndex = newIndex;
    } else if (oldIndex < _currentIndex && newIndex >= _currentIndex) {
      _currentIndex -= 1;
    } else if (oldIndex > _currentIndex && newIndex <= _currentIndex) {
      _currentIndex += 1;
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

  Future<void> playNext({bool userInitiated = true}) async {
    if (_queue.isEmpty) return;
    if (userInitiated) {
      final song = currentSong;
      if (song != null && _stats != null) {
        _stats!.recordSkip(song.id, song.title, song.artist);
      }
    }
    _flushListenSeconds();
    if (_shuffle) {
      final next = _randomIndexExcluding(_currentIndex);
      await _player.seek(Duration.zero, index: next);
      await _player.play();
      return;
    }
    if (await _player.hasNext) {
      await _player.seekToNext();
      await _player.play();
    } else if (_repeatMode == RepeatMode.all) {
      await _player.seek(Duration.zero, index: 0);
      await _player.play();
    }
  }

  Future<void> playPrevious() async {
    if (_queue.isEmpty) return;
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    _flushListenSeconds();
    if (_shuffle) {
      final prev = _randomIndexExcluding(_currentIndex);
      await _player.seek(Duration.zero, index: prev);
      await _player.play();
      return;
    }
    if (await _player.hasPrevious) {
      await _player.seekToPrevious();
      await _player.play();
    } else if (_repeatMode == RepeatMode.all) {
      await _player.seek(Duration.zero, index: _queue.length - 1);
      await _player.play();
    }
  }

  void _onTrackCompleted() {
    if (_repeatMode == RepeatMode.one) {
      _player.seek(Duration.zero);
      _player.play();
    } else if (_shuffle) {
      playNext(userInitiated: false);
    } else if (_repeatMode == RepeatMode.all && _currentIndex == _queue.length - 1) {
      _player.seek(Duration.zero, index: 0);
      _player.play();
    }
    // Non-shuffle, non-final-track completion is already handled by the
    // ConcatenatingAudioSource advancing on its own (currentIndexStream fires).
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
    final song = currentSong;
    final title = song?.id == songId ? song!.title : '';
    final artist = song?.id == songId ? song!.artist : '';
    _stats?.toggleLike(songId, title, artist);
    notifyListeners();
  }

  // ---- Crossfade (opt-in) ----
  void _maybeStartCrossfade(Duration pos) async {
    if (!crossfadeEnabled || _crossfading || _crossfadeTriggered) return;
    final dur = duration;
    if (dur == Duration.zero) return;
    final remaining = dur - pos;
    final hasMore = (await _player.hasNext) || _shuffle || _repeatMode != RepeatMode.off;
    if (!hasMore) return;
    if (remaining.inMilliseconds <= crossfadeSeconds * 1000 &&
        remaining.inMilliseconds > 0) {
      _crossfadeTriggered = true;
      _runCrossfade();
    }
  }

  Future<void> _runCrossfade() async {
    if (_queue.length < 2) return;
    final nextIndex = _shuffle
        ? _randomIndexExcluding(_currentIndex)
        : (_currentIndex + 1) % _queue.length;
    final nextSong = _queue[nextIndex];
    _crossfading = true;

    try {
      _fadePlayer ??= AudioPlayer();
      final fp = _fadePlayer!;
      await fp.setAudioSource(_toSource(nextSong));
      await fp.setVolume(0);
      await fp.play();

      const steps = 12;
      final stepDuration = Duration(milliseconds: (crossfadeSeconds * 1000) ~/ steps);
      final startVolume = _player.volume;
      for (var i = 1; i <= steps; i++) {
        await Future.delayed(stepDuration);
        final t = i / steps;
        await _player.setVolume((startVolume * (1 - t)).clamp(0.0, 1.0));
        await fp.setVolume((startVolume * t).clamp(0.0, 1.0));
      }

      // Hand control back to the main sequence player so queue/index/stats
      // stay authoritative, then silence the temporary fade player.
      if (_shuffle) {
        await _player.seek(Duration.zero, index: nextIndex);
      } else {
        await _player.seekToNext();
      }
      await _player.setVolume(startVolume);
      await _player.play();
      await Future.delayed(const Duration(milliseconds: 150));
      await fp.stop();
    } catch (e) {
      debugPrint('Crossfade error: $e');
    } finally {
      _crossfading = false;
    }
  }

  // ---- Sleep timer ----
  void startSleepTimer(Duration duration) {
    cancelSleepTimer();
    _sleepTimerRemaining = duration;
    _sleepTimer = Timer(duration, () {
      _player.pause();
      _sleepTimerRemaining = null;
      notifyListeners();
    });
    _sleepTimerTick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_sleepTimerRemaining == null) return;
      final remaining = _sleepTimerRemaining! - const Duration(seconds: 1);
      _sleepTimerRemaining = remaining.isNegative ? Duration.zero : remaining;
      notifyListeners();
    });
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimerTick?.cancel();
    _sleepTimer = null;
    _sleepTimerTick = null;
    _sleepTimerRemaining = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _flushListenSeconds();
    _listenTicker?.cancel();
    _sleepTimer?.cancel();
    _sleepTimerTick?.cancel();
    _player.dispose();
    _fadePlayer?.dispose();
    super.dispose();
  }
}
