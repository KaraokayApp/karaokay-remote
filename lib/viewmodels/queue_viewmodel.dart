import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/queue_item.dart';
import '../data/models/song_item.dart';
import '../data/repositories/firestore_queue_repository.dart';
import '../data/services/remote_session.dart';

class QueueViewModel extends ChangeNotifier {
  final RemoteSession _session = RemoteSession.instance;

  FirestoreQueueRepository? _repository;
  StreamSubscription<List<QueueItem>>? _subscription;

  List<QueueItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  QueueViewModel() {
    _session.addListener(_onSessionChanged);
    _onSessionChanged();
  }

  List<QueueItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get hostUid => _session.hostUid;
  String? get currentUid => _session.remoteUid;
  String get remoteName => _session.remoteName;
  bool get isConnected => _session.isConnected;

  bool isOwner(QueueItem item) => item.addedBy == currentUid;

  bool isSongInQueue(String videoId) {
    return _items.any((item) => item.videoId == videoId);
  }

  void _onSessionChanged() {
    final hostUid = _session.hostUid;
    if (hostUid == null || hostUid.isEmpty) {
      _disposeRepository();
      _items = [];
      _errorMessage = null;
      notifyListeners();
      return;
    }

    if (_repository?.hostUid != hostUid) {
      _disposeRepository();
      _repository = FirestoreQueueRepository(hostUid: hostUid);
      _subscribe();
    }
    notifyListeners();
  }

  void _subscribe() {
    _subscription?.cancel();
    final repo = _repository;
    if (repo == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    _subscription = repo.watchQueue().listen(
      (items) {
        _items = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        _isLoading = false;
        _errorMessage = 'Failed to load queue: $e';
        notifyListeners();
      },
    );
  }

  Future<void> refresh() async {
    _subscribe();
  }

  Future<void> addSong(SongItem song) async {
    final repo = _repository;
    if (repo == null) throw StateError('Not connected to a host.');
    await repo.addSong(song, remoteName: _session.remoteName);
  }

  Future<void> deleteItem(QueueItem item) async {
    final repo = _repository;
    if (repo == null) throw StateError('Not connected to a host.');
    await repo.deleteItem(item);
  }

  Future<void> skipItem(QueueItem item) async {
    final repo = _repository;
    if (repo == null) throw StateError('Not connected to a host.');
    await repo.skipItem(item, remoteName: _session.remoteName);
  }

  void _disposeRepository() {
    _subscription?.cancel();
    _subscription = null;
    _repository = null;
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    _disposeRepository();
    super.dispose();
  }
}
