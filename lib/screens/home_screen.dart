import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/sample_songs.dart';
import '../models/song.dart';
import '../services/audio_player_service.dart';
import '../services/library_service.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';
import '../widgets/song_artwork.dart';
import '../widgets/add_to_playlist_sheet.dart';
import 'more_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  List<Song> _catalog(BuildContext context) => [
        ...sampleSongs,
        ...context.read<LibraryService>().localSongs,
      ];

  @override
  Widget build(BuildContext context) {
    final player = context.read<AudioPlayerService>();
    final stats = context.watch<StatsService>();
    final catalog = _catalog(context);
    final madeForYouIds = stats.topSongIds(limit: 15).toSet();
    final madeForYou =
        catalog.where((s) => madeForYouIds.contains(s.id)).toList();

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Good evening',
                      style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: Icon(Icons.settings, color: AppColors.textPrimary),
                    onPressed: () => showMoreSheet(context),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: _QuickPicksGrid(
                songs: catalog.take(6).toList(),
                onTap: (song) => player.playSingle(song, context: catalog),
              ),
            ),
          ),
          if (madeForYou.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
              sliver: SliverToBoxAdapter(
                child: Text('Made for you',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Text('Based on what you actually play, skip and like',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 190,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  itemCount: madeForYou.length,
                  itemBuilder: (context, i) {
                    final song = madeForYou[i];
                    return GestureDetector(
                      onTap: () => player.playSingle(song, context: madeForYou),
                      onLongPress: () => showAddToPlaylistSheet(context, song),
                      child: Container(
                        width: 130,
                        margin: const EdgeInsets.only(right: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SongArtwork(
                              song: song,
                              size: 130,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            const SizedBox(height: 8),
                            Text(song.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600)),
                            Text(song.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text('Playlists for you',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 210,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: samplePlaylists.length,
                itemBuilder: (context, i) {
                  final pl = samplePlaylists[i];
                  return GestureDetector(
                    onTap: () => player.playQueue(pl.songs),
                    child: Container(
                      width: 140,
                      margin: const EdgeInsets.only(right: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SongArtwork(
                            song: pl.songs.first,
                            size: 140,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          const SizedBox(height: 8),
                          Text(pl.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text('Featured tracks',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final song = sampleSongs[i];
                  return GestureDetector(
                    onTap: () => player.playSingle(song, context: sampleSongs),
                    onLongPress: () => showAddToPlaylistSheet(context, song),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          SongArtwork(
                            song: song,
                            size: 56,
                            borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(6)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(song.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: sampleSongs.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickPicksGrid extends StatelessWidget {
  final List<Song> songs;
  final void Function(Song) onTap;
  const _QuickPicksGrid({required this.songs, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 56,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: songs.length,
      itemBuilder: (context, i) {
        final song = songs[i];
        return GestureDetector(
          onTap: () => onTap(song),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                SongArtwork(
                  song: song,
                  size: 56,
                  borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(4)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(song.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
