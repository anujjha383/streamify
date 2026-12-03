import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';

class WrappedScreen extends StatelessWidget {
  const WrappedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsService>();
    final topSongs = stats.topSongStats.take(5).toList();
    final topArtists = stats.topArtists(limit: 5);
    final hours = (stats.totalListenSeconds / 3600);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1DB954), Color(0xFF0D1F14), Color(0xFF000000)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ListView(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 8),
                const Text('Your Streamify Wrapped',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                Text('${hours.toStringAsFixed(1)} hours listened',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600)),
                Text('${stats.totalPlays} songs played',
                    style: const TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 32),
                if (topArtists.isNotEmpty) ...[
                  const Text('Top artists',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  for (var i = 0; i < topArtists.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text('${i + 1}. ${topArtists[i]}',
                          style: const TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  const SizedBox(height: 32),
                ],
                if (topSongs.isNotEmpty) ...[
                  const Text('Top songs',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  for (var i = 0; i < topSongs.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                          '${i + 1}. ${topSongs[i].title} — ${topSongs[i].artist}',
                          style: const TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                ],
                if (topSongs.isEmpty && topArtists.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Text(
                      'Listen to a few songs first — your Wrapped builds up as you use the app.',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
