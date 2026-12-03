import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../services/playlist_service.dart';
import '../theme/app_theme.dart';

void showAddToPlaylistSheet(BuildContext context, Song song) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    builder: (sheetContext) {
      final playlists = sheetContext.watch<PlaylistService>().playlists;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Add to playlist',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ),
            if (playlists.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Create a playlist first from Your Library.',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
            for (final p in playlists)
              ListTile(
                leading: Icon(Icons.queue_music, color: AppColors.textSecondary),
                title: Text(p.name, style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  sheetContext.read<PlaylistService>().addSongToPlaylist(p.name, song);
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Added to ${p.name}')),
                  );
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}
