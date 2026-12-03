import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'services/audio_player_service.dart';
import 'services/library_service.dart';
import 'services/playlist_service.dart';
import 'services/stats_service.dart';
import 'services/theme_service.dart';
import 'screens/root_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.anuj.streamify.channel.audio',
    androidNotificationChannelName: 'Streamify playback',
    androidNotificationOngoing: true,
    androidStopForegroundOnPause: false,
  );
  runApp(const StreamifyApp());
}

class StreamifyApp extends StatelessWidget {
  const StreamifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeService()..load()),
        ChangeNotifierProvider(create: (_) => LibraryService()),
        ChangeNotifierProvider(create: (_) => PlaylistService()..load()),
        ChangeNotifierProvider(create: (_) => StatsService()..load()),
        ChangeNotifierProxyProvider<StatsService, AudioPlayerService>(
          create: (_) => AudioPlayerService(),
          update: (_, stats, player) => player!..attachStats(stats),
        ),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, _) {
          return MaterialApp(
            title: 'Streamify',
            debugShowCheckedModeBanner: false,
            theme: AppThemes.light,
            darkTheme: AppThemes.dark,
            themeMode: themeService.themeMode,
            home: const RootScreen(),
          );
        },
      ),
    );
  }
}
