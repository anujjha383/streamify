# Streamify

A Spotify-style music streaming app built with Flutter. Real streaming audio
playback (just_audio), Home/Search/Library tabs, full now-playing screen with
shuffle/repeat/like, and a mini player.

## Get the installable APK (no setup needed)

1. Go to the **Actions** tab of this repo and wait for the "Build Streamify
   APK" workflow to finish (it runs automatically on every push to `main`),
   or open the **Releases** page on the right side of the repo.
2. Download `app-release.apk` from the latest release.
3. Open the downloaded file on your Android phone. If prompted, allow
   "install from unknown sources" for your browser/files app.
4. Install and open — pick any song and it plays immediately.

## Run it yourself locally

```
flutter pub get
flutter run
```

## Project structure

```
lib/
  main.dart                 entry point
  models/song.dart          Song & Playlist models
  data/sample_songs.dart    sample catalog (real streaming URLs)
  services/audio_player_service.dart   playback engine (just_audio)
  theme/app_theme.dart      dark Spotify-like theme
  screens/                  Home, Search, Library, Now Playing, Root (tabs)
  widgets/                  mini player, song list tile
```

## Replacing the sample songs with your own

Edit `lib/data/sample_songs.dart` and point `audioUrl` at your own hosted
MP3/AAC files (your own server, Firebase Storage, S3, etc.) and `artworkUrl`
at your cover images.
