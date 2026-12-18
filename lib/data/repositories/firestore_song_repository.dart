import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/search_keyword_service.dart';
import '../models/song_item.dart';

class FirestoreSongRepository {
  final FirebaseFirestore _firestore;

  FirestoreSongRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<SongItem>> searchSongs(String query) async {
    final tokens = SearchKeywordService.tokensForQuery(query);
    if (tokens.isEmpty) return const [];

    final snap = await _firestore
        .collection('songs')
        .where('searchKeywords', arrayContainsAny: tokens)
        .limit(50)
        .get();

    final normalizedQuery = SearchKeywordService.normalize(query);
    final results = snap.docs
        .map(SongItem.fromFirestore)
        .where((song) => song.videoId.isNotEmpty)
        .toList();

    results.sort((a, b) {
      final aScore = _score(a, normalizedQuery);
      final bScore = _score(b, normalizedQuery);
      if (aScore != bScore) return bScore.compareTo(aScore);
      final aDate = a.publishedAt?.millisecondsSinceEpoch ?? 0;
      final bDate = b.publishedAt?.millisecondsSinceEpoch ?? 0;
      return bDate.compareTo(aDate);
    });

    return results.take(30).toList();
  }

  int _score(SongItem song, String query) {
    if (query.isEmpty) return 0;
    var score = 0;
    final title = SearchKeywordService.normalize(song.title);
    final channel = SearchKeywordService.normalize(song.channelTitle);
    if (title == query) score += 100;
    if (title.startsWith(query)) score += 60;
    if (title.contains(query)) score += 40;
    if (channel.contains(query)) score += 20;
    return score;
  }
}
