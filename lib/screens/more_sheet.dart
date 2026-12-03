import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_player_service.dart';
import '../services/theme_service.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';
import 'equalizer_screen.dart';
import 'wrapped_screen.dart';

void showMoreSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _MoreSheetContent(),
  );
}

class _MoreSheetContent extends StatelessWidget {
  const _MoreSheetContent();

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AudioPlayerService>();
    final theme = context.watch<ThemeService>();
    final library = context.watch<LibraryService>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Dark theme',
                  style: TextStyle(color: AppColors.textPrimary)),
              value: theme.isDark,
              activeColor: AppColors.accent,
              onChanged: (_) => theme.toggle(),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Crossfade',
                  style: TextStyle(color: AppColors.textPrimary)),
              subtitle: Text('Blend into the next track (${player.crossfadeSeconds}s)',
                  style: TextStyle(color: AppColors.textSecondary)),
              value: player.crossfadeEnabled,
              activeColor: AppColors.accent,
              onChanged: (v) {
                player.crossfadeEnabled = v;
                player.notifyListeners();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.graphic_eq, color: Colors.white),
              title: Text('Equalizer & Bass Boost',
                  style: TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const EqualizerScreen()));
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bedtime_outlined, color: Colors.white),
              title: Text('Sleep timer', style: TextStyle(color: AppColors.textPrimary)),
              subtitle: player.sleepTimerRemaining != null
                  ? Text(
                      '${player.sleepTimerRemaining!.inMinutes}:${(player.sleepTimerRemaining!.inSeconds % 60).toString().padLeft(2, '0')} remaining',
                      style: const TextStyle(color: AppColors.accent))
                  : null,
              onTap: () => _showSleepTimerOptions(context, player),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.auto_graph, color: Colors.white),
              title: Text('Your Streamify Wrapped',
                  style: TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const WrappedScreen()));
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.phone_android, color: Colors.white),
              title: Text('Songs on this phone',
                  style: TextStyle(color: AppColors.textPrimary)),
              subtitle: Text(
                library.loading
                    ? 'Scanning...'
                    : '${library.localSongs.length} songs found',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              trailing: TextButton(
                onPressed: () => library.requestAndLoad(),
                child: const Text('Scan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSleepTimerOptions(BuildContext context, AudioPlayerService player) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final mins in [5, 15, 30, 45, 60])
              ListTile(
                title: Text('$mins minutes',
                    style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  player.startSleepTimer(Duration(minutes: mins));
                  Navigator.pop(context);
                },
              ),
            if (player.sleepTimerRemaining != null)
              ListTile(
                title: const Text('Turn off timer', style: TextStyle(color: AppColors.accent)),
                onTap: () {
                  player.cancelSleepTimer();
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
