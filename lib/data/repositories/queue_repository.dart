import '../models/queue_item.dart';

class QueueRepository {
  /// Dummy items representing Firestore path:
  /// `users/{documentId}/queue/{videoId}`
  Future<List<QueueItem>> fetchQueueItems() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    return [
      QueueItem(
        videoId: 'IbfDM9YecOQ',
        title: 'Bohemian Rhapsody (Karaoke Version)',
        channelTitle: 'Sing King Karaoke',
        artist: 'Queen',
        channelUrl: 'https://www.youtube.com/@SingKingKaraoke',
        thumbnailUrl: 'https://picsum.photos/seed/bohemian/300/200',
        duration: '05:55',
        addedAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      QueueItem(
        videoId: 'dQw4w9WgXcQ',
        title: 'Hotel California - Eagles (Acoustic Karaoke)',
        channelTitle: 'Karaoke Channel HD',
        artist: 'Eagles',
        channelUrl: 'https://www.youtube.com/@KaraokeChannelHD',
        thumbnailUrl: 'https://picsum.photos/seed/hotelcal/300/200',
        duration: '06:30',
        addedAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      QueueItem(
        videoId: 'kJQP7kiw5Fk',
        title: 'Sweet Child O\' Mine - Guns N\' Roses',
        channelTitle: 'Party Karaoke Club',
        artist: 'Guns N\' Roses',
        channelUrl: 'https://www.youtube.com/@PartyKaraokeClub',
        thumbnailUrl: 'https://picsum.photos/seed/sweetchild/300/200',
        duration: '05:03',
        addedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      QueueItem(
        videoId: 'fJ9rUzIMcZQ',
        title: 'Don\'t Stop Believin\' - Journey',
        channelTitle: 'Sing Along Tracks',
        artist: 'Journey',
        channelUrl: 'https://www.youtube.com/@SingAlongTracks',
        thumbnailUrl: 'https://picsum.photos/seed/dontstop/300/200',
        duration: '04:10',
        addedAt: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      QueueItem(
        videoId: 'JGwWNGJdvx8',
        title: 'Shape of You - Ed Sheeran (Lower Key Karaoke)',
        channelTitle: 'Pop Karaoke Central',
        artist: 'Ed Sheeran',
        channelUrl: 'https://www.youtube.com/@PopKaraokeCentral',
        thumbnailUrl: 'https://picsum.photos/seed/shapeofyou/300/200',
        duration: '03:53',
        addedAt: DateTime.now(),
      ),
    ];
  }

  /// Dummy items representing Firestore path:
  /// `songs/{videoId}`
  Future<List<SongItem>> fetchSongs() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    return const [
      SongItem(
        videoId: 'IbfDM9YecOQ',
        title: 'Bohemian Rhapsody (Karaoke Version)',
        channelTitle: 'Sing King Karaoke',
        artist: 'Queen',
        channelUrl: 'https://www.youtube.com/@SingKingKaraoke',
        thumbnailUrl: 'https://picsum.photos/seed/bohemian/300/200',
        duration: '05:55',
      ),
      SongItem(
        videoId: 'YQHsXMglC9A',
        title: 'Hello - Adele (Karaoke with Lyrics)',
        channelTitle: 'Sing King Karaoke',
        artist: 'Adele',
        channelUrl: 'https://www.youtube.com/@SingKingKaraoke',
        thumbnailUrl: 'https://picsum.photos/seed/helloadele/300/200',
        duration: '04:55',
      ),
      SongItem(
        videoId: '3JWTaaS7LdU',
        title: 'I Will Always Love You - Whitney Houston',
        channelTitle: 'Karaoke Hits Official',
        artist: 'Whitney Houston',
        channelUrl: 'https://www.youtube.com/@KaraokeHitsOfficial',
        thumbnailUrl: 'https://picsum.photos/seed/whitney/300/200',
        duration: '04:31',
      ),
      SongItem(
        videoId: '2Vv-BfVoq4g',
        title: 'Perfect - Ed Sheeran (Acoustic Karaoke)',
        channelTitle: 'Pop Karaoke Central',
        artist: 'Ed Sheeran',
        channelUrl: 'https://www.youtube.com/@PopKaraokeCentral',
        thumbnailUrl: 'https://picsum.photos/seed/perfected/300/200',
        duration: '04:23',
      ),
      SongItem(
        videoId: 'hT_nvWreIhg',
        title: 'Counting Stars - OneRepublic (Karaoke)',
        channelTitle: 'Party Karaoke Club',
        artist: 'OneRepublic',
        channelUrl: 'https://www.youtube.com/@PartyKaraokeClub',
        thumbnailUrl: 'https://picsum.photos/seed/countingstars/300/200',
        duration: '04:17',
      ),
      SongItem(
        videoId: '4NRXx6U8ABQ',
        title: 'Blinding Lights - The Weeknd (Karaoke Version)',
        channelTitle: 'Sing Along Tracks',
        artist: 'The Weeknd',
        channelUrl: 'https://www.youtube.com/@SingAlongTracks',
        thumbnailUrl: 'https://picsum.photos/seed/blindinglights/300/200',
        duration: '03:22',
      ),
      SongItem(
        videoId: '09R8_2nJtjg',
        title: 'Sugar - Maroon 5 (Karaoke Instrumental)',
        channelTitle: 'Karaoke Channel HD',
        artist: 'Maroon 5',
        channelUrl: 'https://www.youtube.com/@KaraokeChannelHD',
        thumbnailUrl: 'https://picsum.photos/seed/sugarmaroon5/300/200',
        duration: '03:55',
      ),
    ];
  }
}
