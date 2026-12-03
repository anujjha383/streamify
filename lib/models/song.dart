class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String artworkUrl;
  final String audioUrl;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.artworkUrl,
    required this.audioUrl,
  });
}

class Playlist {
  final String id;
  final String name;
  final String coverUrl;
  final List<Song> songs;

  const Playlist({
    required this.id,
    required this.name,
    required this.coverUrl,
    required this.songs,
  });
}
