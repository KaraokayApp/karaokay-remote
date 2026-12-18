import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PairingRepository {
  final FirebaseFirestore _firestore;

  PairingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  String? get _remoteUid => FirebaseAuth.instance.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _requestRef(String hostUid) {
    return _firestore
        .collection('users')
        .doc(hostUid)
        .collection('remoteRequests')
        .doc(_remoteUid);
  }

  DocumentReference<Map<String, dynamic>> _deviceRef(String hostUid) {
    return _firestore
        .collection('users')
        .doc(hostUid)
        .collection('remoteDevices')
        .doc(_remoteUid);
  }

  Future<void> requestPairing(String hostUid, String remoteName) async {
    final uid = _remoteUid;
    if (uid == null) {
      throw StateError('Remote is not signed in.');
    }
    await _requestRef(hostUid).set({
      'remoteUid': uid,
      'remoteName': remoteName.isEmpty ? 'Remote' : remoteName,
      'status': 'pending',
      'requestedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<bool> watchApproval(String hostUid) {
    return _deviceRef(hostUid).snapshots().map((doc) => doc.exists);
  }

  Future<bool> requestAndWait(
    String hostUid,
    String remoteName, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    await requestPairing(hostUid, remoteName);
    final completer = Completer<bool>();
    late StreamSubscription<bool> sub;
    sub = watchApproval(hostUid).listen((approved) {
      if (approved && !completer.isCompleted) {
        completer.complete(true);
      }
    });
    Timer(timeout, () {
      if (!completer.isCompleted) completer.complete(false);
    });
    try {
      return await completer.future;
    } finally {
      await sub.cancel();
    }
  }
}
