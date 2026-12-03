import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_player_service.dart';
import '../theme/app_theme.dart';
import '../widgets/song_artwork.dart';
import 'queue_screen.dart';
import 'more_sheet.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString();
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AudioPlayerService>();
    final song = player.currentSong;

    if (song == null) {
      return const Scaffold(body: Center(child: Text('Nothing playing')));
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_down,
                        color: Colors.white, size: 32),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Text('NOW PLAYING',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.more_horiz, color: Colors.white),
                        onPressed: () => showMoreSheet(context),
                      ),
                      IconButton(
                        icon: const Icon(Icons.queue_music, color: Colors.white),
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const QueueScreen())),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              SongArtwork(
                song: song,
                size: MediaQuery.of(context).size.width - 48,
                borderRadius: BorderRadius.circular(8),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(song.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(song.artist,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 16)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      player.isLiked(song.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: player.isLiked(song.id)
                          ? AppColors.accent
                          : Colors.white,
                      size: 28,
                    ),
                    onPressed: () => player.toggleLike(song.id),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 5),
                ),
                child: Slider(
                  min: 0,
                  max: player.duration.inMilliseconds > 0
                      ? player.duration.inMilliseconds.toDouble()
                      : 1,
                  value: player.position.inMilliseconds
                      .clamp(0, player.duration.inMilliseconds > 0
                          ? player.duration.inMilliseconds
                          : 1)
                      .toDouble(),
                  onChanged: (v) =>
                      player.seek(Duration(milliseconds: v.round())),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_fmt(player.position),
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    Text(_fmt(player.duration),
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.shuffle,
                        color: player.shuffleEnabled
                            ? AppColors.accent
                            : Colors.white70,
                        size: 22),
                    onPressed: player.toggleShuffle,
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_previous,
                        color: Colors.white, size: 36),
                    onPressed: player.playPrevious,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                    child: IconButton(
                      icon: Icon(
                        player.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.black,
                        size: 36,
                      ),
                      onPressed: player.togglePlayPause,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next,
                        color: Colors.white, size: 36),
                    onPressed: player.playNext,
                  ),
                  IconButton(
                    icon: Icon(
                      player.repeatMode == RepeatMode.one
                          ? Icons.repeat_one
                          : Icons.repeat,
                      color: player.repeatMode == RepeatMode.off
                          ? Colors.white70
                          : AppColors.accent,
                      size: 22,
                    ),
                    onPressed: player.cycleRepeatMode,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
