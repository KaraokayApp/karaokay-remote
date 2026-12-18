import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/duration_formatter.dart';

class QueueItem {
  final String queueItemId;
  final String videoId;
  final String title;
  final String channelTitle;
  final String channelId;
  final String artist;
  final String thumbnailUrl;
  final String duration;
  final String durationDisplay;
  final String addedBy;
  final String addedByName;
  final String source;
  final String status;
  final int queueOrder;
  final DateTime? addedAt;

  const QueueItem({
    required this.queueItemId,
    required this.videoId,
    required this.title,
    required this.channelTitle,
    required this.channelId,
    required this.artist,
    required this.thumbnailUrl,
    required this.duration,
    required this.durationDisplay,
    required this.addedBy,
    required this.addedByName,
    required this.source,
    required this.status,
    required this.queueOrder,
    this.addedAt,
  });

  bool get isPlaying => status == 'playing';

  factory QueueItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final duration = data['duration']?.toString() ?? 'PT0S';
    return QueueItem(
      queueItemId: data['queueItemId']?.toString() ?? doc.id,
      videoId: data['videoId']?.toString() ?? doc.id,
      title: data['title']?.toString() ?? '',
      channelTitle: data['channelTitle']?.toString() ?? '',
      channelId: data['channelId']?.toString() ?? '',
      artist: data['artist']?.toString() ?? '',
      thumbnailUrl: data['thumbnails']?.toString() ??
          data['thumbnailUrl']?.toString() ??
          '',
      duration: duration,
      durationDisplay: data['durationDisplay']?.toString() ??
          DurationFormatter.formatIso(duration),
      addedBy: data['addedBy']?.toString() ?? '',
      addedByName: data['addedByName']?.toString() ?? '',
      source: data['source']?.toString() ?? '',
      status: data['status']?.toString() ?? 'queued',
      queueOrder: (data['queueOrder'] as num?)?.toInt() ?? 0,
      addedAt: _toDateTime(data['addedAt']),
    );
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
