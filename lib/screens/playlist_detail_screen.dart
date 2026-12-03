import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/audio_player_service.dart';
import '../services/playlist_service.dart';
import '../theme/app_theme.dart';
import '../widgets/song_tile.dart';

class PlaylistDetailScreen extends StatelessWidget {
  final String playlistName;
  const PlaylistDetailScreen({super.key, required this.playlistName});

  @override
  Widget build(BuildContext context) {
    final playlists = context.watch<PlaylistService>();
    final playlist = playlists.playlists.firstWhere(
      (p) => p.name == playlistName,
      orElse: () => UserPlaylist(name: playlistName, songs: []),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(playlist.name, style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: playlist.songs.isEmpty
                ? null
                : () {
                    final text = '${playlist.name}\n\n${playlist.songs.map((s) => '• ${s.title} — ${s.artist}').join('\n')}\n\nMade with Streamify';
                    Share.share(text);
                  },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              context.read<PlaylistService>().deletePlaylist(playlist.name);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: playlist.songs.isEmpty
                      ? null
                      : () => context
                          .read<AudioPlayerService>()
                          .playQueue(playlist.songs),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: playlist.songs.isEmpty
                ? Center(
                    child: Text('No songs yet — add some from Home or Search.',
                        style: TextStyle(color: AppColors.textSecondary)))
                : ListView.builder(
                    itemCount: playlist.songs.length,
                    itemBuilder: (context, i) {
                      final song = playlist.songs[i];
                      return Dismissible(
                        key: ValueKey(song.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => context
                            .read<PlaylistService>()
                            .removeSongFromPlaylist(playlist.name, song.id),
                        child: SongTile(
                          song: song,
                          onTap: () => context
                              .read<AudioPlayerService>()
                              .playSingle(song, context: playlist.songs),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
