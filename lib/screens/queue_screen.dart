import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_player_service.dart';
import '../theme/app_theme.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AudioPlayerService>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Up next', style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      body: ReorderableListView.builder(
        itemCount: player.queue.length,
        onReorder: (oldIndex, newIndex) {
          if (newIndex > oldIndex) newIndex -= 1;
          player.reorderQueue(oldIndex, newIndex);
        },
        itemBuilder: (context, i) {
          final song = player.queue[i];
          final isCurrent = i == player.currentIndex;
          return ListTile(
            key: ValueKey(song.id + i.toString()),
            tileColor: isCurrent ? AppColors.card : null,
            leading: Icon(
              isCurrent ? Icons.volume_up : Icons.music_note,
              color: isCurrent ? AppColors.accent : AppColors.textSecondary,
            ),
            title: Text(song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: isCurrent ? AppColors.accent : AppColors.textPrimary)),
            subtitle: Text(song.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textSecondary)),
            trailing: isCurrent
                ? null
                : IconButton(
                    icon: Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => player.removeFromQueue(i),
                  ),
          );
        },
      ),
    );
  }
}
