import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/sample_songs.dart';
import '../models/song.dart';
import '../services/audio_player_service.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';
import '../widgets/song_tile.dart';
import '../widgets/add_to_playlist_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final player = context.read<AudioPlayerService>();
    final localSongs = context.watch<LibraryService>().localSongs;
    final catalog = <Song>[...sampleSongs, ...localSongs];
    final results = _query.isEmpty
        ? <Song>[]
        : catalog
            .where((s) =>
                s.title.toLowerCase().contains(_query.toLowerCase()) ||
                s.artist.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Search',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Songs or artists',
                hintStyle: const TextStyle(color: Colors.black54),
                prefixIcon: const Icon(Icons.search, color: Colors.black54),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _query.isEmpty
                  ? GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.6,
                      ),
                      itemCount: _genres.length,
                      itemBuilder: (context, i) => _GenreCard(
                          label: _genres[i].$1, color: _genres[i].$2),
                    )
                  : ListView(
                      children: results
                          .map((song) => SongTile(
                                song: song,
                                onTap: () =>
                                    player.playSingle(song, context: results),
                                onLongPress: () =>
                                    showAddToPlaylistSheet(context, song),
                              ))
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static final List<(String, Color)> _genres = [
    ('Pop', const Color(0xFF8C67AB)),
    ('Hip-Hop', const Color(0xFFBA5D07)),
    ('Electronic', const Color(0xFF1E3264)),
    ('Chill', const Color(0xFF477D95)),
    ('Rock', const Color(0xFFE91429)),
    ('Indie', const Color(0xFF148A08)),
  ];
}

class _GenreCard extends StatelessWidget {
  final String label;
  final Color color;
  const _GenreCard({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.topLeft,
      child: Text(label,
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
