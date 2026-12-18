import 'package:cloud_firestore/cloud_firestore.dart';

class SongItem {
  final String videoId;
  final String title;
  final String channelTitle;
  final String channelId;
  final String artist;
  final String thumbnailUrl;
  final String duration;
  final String durationDisplay;
  final DateTime? publishedAt;

  const SongItem({
    required this.videoId,
    required this.title,
    required this.channelTitle,
    required this.channelId,
    required this.artist,
    required this.thumbnailUrl,
    required this.duration,
    required this.durationDisplay,
    this.publishedAt,
  });

  factory SongItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final videoId = data['videoId']?.toString() ?? doc.id;
    return SongItem(
      videoId: videoId,
      title: data['title']?.toString() ?? '',
      channelTitle: data['channelTitle']?.toString() ?? '',
      channelId: data['channelId']?.toString() ?? '',
      artist: data['artist']?.toString() ?? '',
      thumbnailUrl: data['thumbnails']?.toString() ??
          data['thumbnailUrl']?.toString() ??
          '',
      duration: data['duration']?.toString() ?? 'PT0S',
      durationDisplay: data['durationDisplay']?.toString() ?? '',
      publishedAt: _toDateTime(data['publishedAt']),
    );
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
