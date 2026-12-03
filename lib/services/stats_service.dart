import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SongStat {
  final String songId;
  String title;
  String artist;
  int playCount;
  int skipCount;
  int listenSeconds;
  bool liked;

  SongStat({
    required this.songId,
    required this.title,
    required this.artist,
    this.playCount = 0,
    this.skipCount = 0,
    this.listenSeconds = 0,
    this.liked = false,
  });

  double get score => (playCount * 20) + listenSeconds - (skipCount * 30);

  Map<String, dynamic> toJson() => {
        'songId': songId,
        'title': title,
        'artist': artist,
        'playCount': playCount,
        'skipCount': skipCount,
        'listenSeconds': listenSeconds,
        'liked': liked,
      };

  factory SongStat.fromJson(Map<String, dynamic> j) => SongStat(
        songId: j['songId'] as String,
        title: j['title'] as String? ?? '',
        artist: j['artist'] as String? ?? '',
        playCount: j['playCount'] as int? ?? 0,
        skipCount: j['skipCount'] as int? ?? 0,
        listenSeconds: j['listenSeconds'] as int? ?? 0,
        liked: j['liked'] as bool? ?? false,
      );
}

/// On-device listening history that powers "Made for you" and the yearly
/// summary. Nothing here leaves the phone or calls any external AI service —
/// it is plain counting of plays, skips and listening time, stored locally.
class StatsService extends ChangeNotifier {
  static const _prefKey = 'song_stats_v1';
  final Map<String, SongStat> _stats = {};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw != null) {
      try {
        final Map decoded = jsonDecode(raw);
        decoded.forEach((key, value) {
          _stats[key] = SongStat.fromJson(value as Map<String, dynamic>);
        });
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_stats.map((k, v) => MapEntry(k, v.toJson())));
    await prefs.setString(_prefKey, raw);
  }

  SongStat _ensure(String id, String title, String artist) {
    return _stats.putIfAbsent(
      id,
      () => SongStat(songId: id, title: title, artist: artist),
    );
  }

  void recordPlay(String id, String title, String artist) {
    final s = _ensure(id, title, artist);
    s.playCount += 1;
    notifyListeners();
    _persist();
  }

  void recordListenSeconds(String id, String title, String artist, int seconds) {
    if (seconds <= 0) return;
    final s = _ensure(id, title, artist);
    s.listenSeconds += seconds;
    notifyListeners();
    _persist();
  }

  void recordSkip(String id, String title, String artist) {
    final s = _ensure(id, title, artist);
    s.skipCount += 1;
    notifyListeners();
    _persist();
  }

  bool isLiked(String id) => _stats[id]?.liked ?? false;

  void toggleLike(String id, String title, String artist) {
    final s = _ensure(id, title, artist);
    s.liked = !s.liked;
    notifyListeners();
    _persist();
  }

  List<String> get likedSongIds =>
      _stats.values.where((s) => s.liked).map((s) => s.songId).toList();

  /// Song ids ranked by listening behaviour, highest first.
  List<String> topSongIds({int limit = 20}) {
    final list = _stats.values.where((s) => s.score > 0).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return list.take(limit).map((s) => s.songId).toList();
  }

  /// Artists ranked by combined score across their songs.
  List<String> topArtists({int limit = 5}) {
    final byArtist = <String, double>{};
    for (final s in _stats.values) {
      if (s.artist.isEmpty) continue;
      byArtist[s.artist] = (byArtist[s.artist] ?? 0) + s.score;
    }
    final entries = byArtist.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).map((e) => e.key).toList();
  }

  int get totalListenSeconds =>
      _stats.values.fold(0, (sum, s) => sum + s.listenSeconds);

  int get totalPlays => _stats.values.fold(0, (sum, s) => sum + s.playCount);

  List<SongStat> get topSongStats {
    final list = _stats.values.where((s) => s.score > 0).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return list;
  }
}
