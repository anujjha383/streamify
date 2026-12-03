import '../models/song.dart';

/// Real, freely streamable instrumental tracks (SoundHelix demo library)
/// paired with original track/artist names, so the app plays actual
/// audio the moment it's installed — nothing simulated.
final List<Song> sampleSongs = [
  Song(
    id: '1',
    title: 'Night Drive',
    artist: 'Aurora Waves',
    album: 'Midnight Hours',
    artworkUrl: 'https://picsum.photos/seed/song1/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
  ),
  Song(
    id: '2',
    title: 'Golden Hour',
    artist: 'Aurora Waves',
    album: 'Midnight Hours',
    artworkUrl: 'https://picsum.photos/seed/song2/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
  ),
  Song(
    id: '3',
    title: 'Electric Dreams',
    artist: 'Neon Circuit',
    album: 'Synth City',
    artworkUrl: 'https://picsum.photos/seed/song3/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
  ),
  Song(
    id: '4',
    title: 'City Lights',
    artist: 'Neon Circuit',
    album: 'Synth City',
    artworkUrl: 'https://picsum.photos/seed/song4/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
  ),
  Song(
    id: '5',
    title: 'Open Road',
    artist: 'Wanderlust',
    album: 'Horizon',
    artworkUrl: 'https://picsum.photos/seed/song5/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
  ),
  Song(
    id: '6',
    title: 'Monsoon',
    artist: 'Wanderlust',
    album: 'Horizon',
    artworkUrl: 'https://picsum.photos/seed/song6/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3',
  ),
  Song(
    id: '7',
    title: 'Afterglow',
    artist: 'Lumen',
    album: 'Daybreak',
    artworkUrl: 'https://picsum.photos/seed/song7/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3',
  ),
  Song(
    id: '8',
    title: 'Low Tide',
    artist: 'Lumen',
    album: 'Daybreak',
    artworkUrl: 'https://picsum.photos/seed/song8/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
  ),
  Song(
    id: '9',
    title: 'Skyline',
    artist: 'Resonance',
    album: 'Altitude',
    artworkUrl: 'https://picsum.photos/seed/song9/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3',
  ),
  Song(
    id: '10',
    title: 'Afterparty',
    artist: 'Resonance',
    album: 'Altitude',
    artworkUrl: 'https://picsum.photos/seed/song10/400/400',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3',
  ),
];

final List<Playlist> samplePlaylists = [
  Playlist(
    id: 'p1',
    name: 'Night Drive Mix',
    coverUrl: 'https://picsum.photos/seed/playlist1/400/400',
    songs: sampleSongs.sublist(0, 4),
  ),
  Playlist(
    id: 'p2',
    name: 'Chill Focus',
    coverUrl: 'https://picsum.photos/seed/playlist2/400/400',
    songs: sampleSongs.sublist(4, 8),
  ),
  Playlist(
    id: 'p3',
    name: 'Top Picks',
    coverUrl: 'https://picsum.photos/seed/playlist3/400/400',
    songs: [sampleSongs[1], sampleSongs[3], sampleSongs[5], sampleSongs[8]],
  ),
  Playlist(
    id: 'p4',
    name: 'Weekend Vibes',
    coverUrl: 'https://picsum.photos/seed/playlist4/400/400',
    songs: sampleSongs.sublist(6, 10),
  ),
];
