import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/models/song_item.dart';
import '../data/repositories/catalog_repository.dart';

class CatalogViewModel extends ChangeNotifier {
  final CatalogRepository _repository;

  CatalogViewModel({CatalogRepository? repository})
      : _repository = repository ?? CatalogRepository();

  String _urlOrId = '';
  bool _isAdding = false;
  bool _requiresSignIn = false;
  String? _statusMessage;
  SongItem? _addedSong;

  String get urlOrId => _urlOrId;
  bool get isAdding => _isAdding;
  bool get requiresSignIn => _requiresSignIn;
  String? get statusMessage => _statusMessage;
  SongItem? get addedSong => _addedSong;

  void setUrlOrId(String value) {
    _urlOrId = value;
    notifyListeners();
  }

  Future<SongItem?> addSong() async {
    final input = _urlOrId.trim();
    if (input.isEmpty) {
      _statusMessage = 'Enter a YouTube URL or video ID.';
      notifyListeners();
      return null;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) {
      _requiresSignIn = true;
      _statusMessage = 'Sign in to add songs to the catalog.';
      notifyListeners();
      return null;
    }
    _requiresSignIn = false;

    _isAdding = true;
    _statusMessage = null;
    _addedSong = null;
    notifyListeners();

    try {
      final song = await _repository.addSongByUrl(input);
      _addedSong = song;
      _statusMessage = 'Added "${song.title}" to catalog.';
      return song;
    } catch (e) {
      _statusMessage = 'Failed to add song: $e';
      return null;
    } finally {
      _isAdding = false;
      notifyListeners();
    }
  }
}
