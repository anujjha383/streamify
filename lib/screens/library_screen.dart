import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/sample_songs.dart';
import '../models/song.dart';
import '../services/audio_player_service.dart';
import '../services/library_service.dart';
import '../services/playlist_service.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';
import '../widgets/song_tile.dart';
import '../widgets/song_artwork.dart';
import 'playlist_detail_screen.dart';
import 'more_sheet.dart';
import '../widgets/add_to_playlist_sheet.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  List<Song> _allKnownSongs(BuildContext context) {
    final library = context.read<LibraryService>();
    final playlists = context.read<PlaylistService>();
    final map = <String, Song>{};
    for (final s in sampleSongs) {
      map[s.id] = s;
    }
    for (final s in library.localSongs) {
      map[s.id] = s;
    }
    for (final p in playlists.playlists) {
      for (final s in p.songs) {
        map[s.id] = s;
      }
    }
    return map.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsService>();
    final library = context.watch<LibraryService>();
    final userPlaylists = context.watch<PlaylistService>().playlists;
    final allSongs = _allKnownSongs(context);
    final likedIds = stats.likedSongIds.toSet();
    final liked = allSongs.where((s) => likedIds.contains(s.id)).toList();

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Your Library',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.settings, color: AppColors.textPrimary),
                      onPressed: () => showMoreSheet(context),
                    ),
                    IconButton(
                      icon: Icon(Icons.add, color: AppColors.textPrimary),
                      onPressed: () => _showCreatePlaylistDialog(context),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: liked.isEmpty
                  ? null
                  : () => context.read<AudioPlayerService>().playQueue(liked),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5038A0), Color(0xFF8C67AB)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Liked Songs',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        Text('${liked.length} songs',
                            style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (!library.permissionGranted)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: OutlinedButton.icon(
                  onPressed: () => library.requestAndLoad(),
                  icon: const Icon(Icons.phone_android),
                  label: const Text('Add songs from this phone'),
                ),
              ),
            Expanded(
              child: ListView(
                children: [
                  const SizedBox(height: 12),
                  Text('Playlists',
                      style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  ...userPlaylists.map((pl) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(Icons.queue_music,
                              color: AppColors.textSecondary),
                        ),
                        title: Text(pl.name,
                            style: TextStyle(color: AppColors.textPrimary)),
                        subtitle: Text('${pl.songs.length} songs',
                            style: TextStyle(color: AppColors.textSecondary)),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  PlaylistDetailScreen(playlistName: pl.name)),
                        ),
                      )),
                  ...samplePlaylists.map((pl) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SongArtwork(
                          song: pl.songs.first,
                          size: 48,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        title: Text(pl.name,
                            style: TextStyle(color: AppColors.textPrimary)),
                        subtitle: Text('${pl.songs.length} songs',
                            style: TextStyle(color: AppColors.textSecondary)),
                        onTap: () =>
                            context.read<AudioPlayerService>().playQueue(pl.songs),
                      )),
                  if (library.localSongs.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('On this phone (${library.localSongs.length})',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    ...library.localSongs.take(50).map((song) => SongTile(
                          song: song,
                          onTap: () => context
                              .read<AudioPlayerService>()
                              .playSingle(song, context: library.localSongs),
                          onLongPress: () => showAddToPlaylistSheet(context, song),
                        )),
                  ],
                  if (liked.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Liked tracks',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold)),
                    ...liked.map((song) => SongTile(
                          song: song,
                          trailingLiked: true,
                          onTap: () => context
                              .read<AudioPlayerService>()
                              .playSingle(song, context: liked),
                          onLongPress: () => showAddToPlaylistSheet(context, song),
                        )),
                  ],
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('New playlist', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<PlaylistService>().createPlaylist(controller.text);
              Navigator.pop(dialogContext);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
