import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/song.dart';
import '../theme/app_theme.dart';

/// Shows cover art for a remote/sample song, or a plain music-note tile for
/// a song read from the phone's own storage (local files don't have a
/// network artwork URL).
class SongArtwork extends StatelessWidget {
  final Song song;
  final double size;
  final BorderRadius? borderRadius;

  const SongArtwork({
    super.key,
    required this.song,
    required this.size,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(4);
    if (song.isLocal || song.artworkUrl.isEmpty) {
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          width: size,
          height: size,
          color: AppColors.card,
          child: Icon(Icons.music_note,
              color: AppColors.textSecondary, size: size * 0.5),
        ),
      );
    }
    return ClipRRect(
      borderRadius: radius,
      child: CachedNetworkImage(
        imageUrl: song.artworkUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => Container(
          width: size,
          height: size,
          color: AppColors.card,
          child: Icon(Icons.music_note,
              color: AppColors.textSecondary, size: size * 0.5),
        ),
      ),
    );
  }
}
