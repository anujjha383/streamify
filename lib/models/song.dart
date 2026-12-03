class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String artworkUrl;
  final String audioUrl;
  final bool isLocal;
  final int? localId; // on_audio_query SongModel.id, used to load artwork

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.artworkUrl,
    required this.audioUrl,
    this.isLocal = false,
    this.localId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'artworkUrl': artworkUrl,
        'audioUrl': audioUrl,
        'isLocal': isLocal,
        'localId': localId,
      };

  factory Song.fromJson(Map<String, dynamic> json) => Song(
        id: json['id'] as String,
        title: json['title'] as String,
        artist: json['artist'] as String,
        album: json['album'] as String,
        artworkUrl: json['artworkUrl'] as String? ?? '',
        audioUrl: json['audioUrl'] as String,
        isLocal: json['isLocal'] as bool? ?? false,
        localId: json['localId'] as int?,
      );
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
