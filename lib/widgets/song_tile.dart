import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/song.dart';
import '../theme/app_theme.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final int? index;
  final VoidCallback onTap;
  final bool trailingLiked;

  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.index,
    this.trailingLiked = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: index != null
          ? SizedBox(
              width: 36,
              child: Text('${index! + 1}',
                  style: const TextStyle(color: AppColors.textSecondary)),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: CachedNetworkImage(
                imageUrl: song.artworkUrl,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
            ),
      title: Text(song.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      subtitle: Text(song.artist,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textSecondary)),
      trailing: trailingLiked
          ? const Icon(Icons.favorite, color: AppColors.accent, size: 20)
          : null,
      onTap: onTap,
    );
  }
}
