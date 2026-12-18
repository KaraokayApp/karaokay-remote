import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/queue_item.dart';
import '../models/song_item.dart';

class FirestoreQueueRepository {
  final FirebaseFirestore _firestore;
  final String hostUid;

  FirestoreQueueRepository({
    required this.hostUid,
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _queueCol => _firestore
      .collection('users')
      .doc(hostUid)
      .collection('queue');

  CollectionReference<Map<String, dynamic>> get _commandsCol => _firestore
      .collection('users')
      .doc(hostUid)
      .collection('remoteCommands');

  String? get _remoteUid => FirebaseAuth.instance.currentUser?.uid;

  Stream<List<QueueItem>> watchQueue() {
    return _queueCol.snapshots().map((snap) {
      final items = snap.docs.map(QueueItem.fromFirestore).toList();
      items.sort((a, b) {
        final order = a.queueOrder.compareTo(b.queueOrder);
        if (order != 0) return order;
        final aTime = a.addedAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.addedAt?.millisecondsSinceEpoch ?? 0;
        return aTime.compareTo(bTime);
      });
      return items;
    });
  }

  Future<void> addSong(
    SongItem song, {
    required String remoteName,
  }) async {
    final uid = _remoteUid;
    if (uid == null) throw StateError('Remote is not signed in.');
    final docRef = _queueCol.doc();
    await docRef.set({
      'queueItemId': docRef.id,
      'videoId': song.videoId,
      'title': song.title,
      'channelTitle': song.channelTitle,
      'channelId': song.channelId,
      'artist': song.artist,
      'thumbnails': song.thumbnailUrl,
      'duration': song.duration,
      'durationDisplay': song.durationDisplay,
      'addedAt': FieldValue.serverTimestamp(),
      'addedBy': uid,
      'addedByName': remoteName.isEmpty ? 'Remote' : remoteName,
      'source': 'remote',
      'status': 'queued',
      'queueOrder': 9999,
    });
  }

  Future<void> deleteItem(QueueItem item) async {
    if (item.addedBy != _remoteUid) {
      throw StateError('Only the owner can remove this item.');
    }
    await _queueCol.doc(item.queueItemId).delete();
  }

  Future<void> skipItem(QueueItem item, {required String remoteName}) async {
    final uid = _remoteUid;
    if (uid == null) throw StateError('Remote is not signed in.');
    if (item.addedBy != uid) {
      throw StateError('Only the owner can skip this item.');
    }
    await _commandsCol.add({
      'type': 'skip',
      'targetQueueItemId': item.queueItemId,
      'requestedBy': uid,
      'requestedByName': remoteName.isEmpty ? 'Remote' : remoteName,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
