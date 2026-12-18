import 'package:cloud_functions/cloud_functions.dart';

import '../models/song_item.dart';
import '../../core/utils/duration_formatter.dart';

class CatalogRepository {
  final FirebaseFunctions _functions;

  CatalogRepository({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  Future<SongItem> addSongByUrl(String urlOrId) async {
    final callable = _functions.httpsCallable('addYoutubeSongByUrl');
    final result = await callable.call({'urlOrId': urlOrId});
    final data = Map<String, dynamic>.from(result.data as Map);
    final songData = Map<String, dynamic>.from(data['song'] as Map? ?? {});
    final videoId = songData['videoId']?.toString() ?? '';
    final duration = songData['duration']?.toString() ?? 'PT0S';
    return SongItem(
      videoId: videoId,
      title: songData['title']?.toString() ?? '',
      channelTitle: songData['channelTitle']?.toString() ?? '',
      channelId: '',
      artist: '',
      thumbnailUrl: songData['thumbnails']?.toString() ?? '',
      duration: duration,
      durationDisplay: DurationFormatter.formatIso(duration),
    );
  }
}
