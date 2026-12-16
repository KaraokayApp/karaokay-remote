class SongItem {
  final String videoId;
  final String title;
  final String channelTitle;
  final String artist;
  final String channelUrl;
  final String thumbnailUrl;
  final String duration;
  final DateTime? addedAt;

  const SongItem({
    required this.videoId,
    required this.title,
    required this.channelTitle,
    required this.artist,
    required this.channelUrl,
    required this.thumbnailUrl,
    required this.duration,
    this.addedAt,
  });

  factory SongItem.fromMap(Map<String, dynamic> map, String videoId) {
    return SongItem(
      videoId: videoId,
      title: map['title'] ?? '',
      channelTitle: map['channelTitle'] ?? '',
      artist: map['artist'] ?? '',
      channelUrl: map['channelUrl'] ?? '',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      duration: map['duration'] ?? '',
      addedAt: map['addedAt'] != null
          ? DateTime.tryParse(map['addedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'videoId': videoId,
      'title': title,
      'channelTitle': channelTitle,
      'artist': artist,
      'channelUrl': channelUrl,
      'thumbnailUrl': thumbnailUrl,
      'duration': duration,
      if (addedAt != null) 'addedAt': addedAt!.toIso8601String(),
    };
  }

  SongItem copyWith({
    String? videoId,
    String? title,
    String? channelTitle,
    String? artist,
    String? channelUrl,
    String? thumbnailUrl,
    String? duration,
    DateTime? addedAt,
  }) {
    return SongItem(
      videoId: videoId ?? this.videoId,
      title: title ?? this.title,
      channelTitle: channelTitle ?? this.channelTitle,
      artist: artist ?? this.artist,
      channelUrl: channelUrl ?? this.channelUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      duration: duration ?? this.duration,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

// Alias QueueItem to SongItem for backward compatibility if needed
typedef QueueItem = SongItem;
