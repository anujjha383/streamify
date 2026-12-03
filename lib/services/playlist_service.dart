import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song.dart';

/// User-created playlists, persisted on-device (shared_preferences).
class UserPlaylist {
  String name;
  List<Song> songs;
  UserPlaylist({required this.name, required this.songs});

  Map<String, dynamic> toJson() => {
        'name': name,
        'songs': songs.map((s) => s.toJson()).toList(),
      };

  factory UserPlaylist.fromJson(Map<String, dynamic> json) => UserPlaylist(
        name: json['name'] as String,
        songs: (json['songs'] as List)
            .map((s) => Song.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

class PlaylistService extends ChangeNotifier {
  static const _prefKey = 'user_playlists_v1';
  List<UserPlaylist> _playlists = [];

  List<UserPlaylist> get playlists => _playlists;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw != null) {
      try {
        final List decoded = jsonDecode(raw);
        _playlists =
            decoded.map((e) => UserPlaylist.fromJson(e as Map<String, dynamic>)).toList();
      } catch (_) {
        _playlists = [];
      }
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_playlists.map((p) => p.toJson()).toList());
    await prefs.setString(_prefKey, raw);
  }

  Future<void> createPlaylist(String name) async {
    if (name.trim().isEmpty) return;
    if (_playlists.any((p) => p.name.toLowerCase() == name.toLowerCase())) return;
    _playlists.add(UserPlaylist(name: name.trim(), songs: []));
    notifyListeners();
    await _persist();
  }

  Future<void> deletePlaylist(String name) async {
    _playlists.removeWhere((p) => p.name == name);
    notifyListeners();
    await _persist();
  }

  Future<void> addSongToPlaylist(String playlistName, Song song) async {
    final playlist = _playlists.firstWhere((p) => p.name == playlistName);
    if (playlist.songs.any((s) => s.id == song.id)) return;
    playlist.songs.add(song);
    notifyListeners();
    await _persist();
  }

  Future<void> removeSongFromPlaylist(String playlistName, String songId) async {
    final playlist = _playlists.firstWhere((p) => p.name == playlistName);
    playlist.songs.removeWhere((s) => s.id == songId);
    notifyListeners();
    await _persist();
  }
}
