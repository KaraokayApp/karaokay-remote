import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/song_item.dart';
import '../data/repositories/firestore_song_repository.dart';

class SearchViewModel extends ChangeNotifier {
  final FirestoreSongRepository _repository;

  SearchViewModel({FirestoreSongRepository? repository})
      : _repository = repository ?? FirestoreSongRepository();

  String _query = '';
  List<SongItem> _results = [];
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _debounce;

  String get query => _query;
  List<SongItem> get results => _results;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void onQueryChanged(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), search);
    notifyListeners();
  }

  Future<void> search() async {
    final q = _query.trim();
    if (q.length < 2) {
      _results = [];
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _results = await _repository.searchSongs(q);
    } catch (e) {
      _errorMessage = 'Search failed: $e';
      _results = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
