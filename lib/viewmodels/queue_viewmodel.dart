import 'package:flutter/foundation.dart';
import '../data/models/queue_item.dart';
import '../data/repositories/queue_repository.dart';

class QueueViewModel extends ChangeNotifier {
  final QueueRepository _repository = QueueRepository();

  List<QueueItem> _items = [];
  List<SongItem> _songs = [];
  bool _isBrowseMode = false;
  bool _isLoading = false;
  bool _isSongsLoading = false;
  String? _errorMessage;
  String? _songsErrorMessage;

  List<QueueItem> get items => _items;
  List<SongItem> get songs => _songs;
  bool get isBrowseMode => _isBrowseMode;
  bool get isLoading => _isLoading;
  bool get isSongsLoading => _isSongsLoading;
  String? get errorMessage => _errorMessage;
  String? get songsErrorMessage => _songsErrorMessage;

  QueueViewModel() {
    loadQueue();
  }

  bool isSongInQueue(String videoId) {
    return _items.any((item) => item.videoId == videoId);
  }

  Future<void> toggleBrowseMode() async {
    _isBrowseMode = !_isBrowseMode;
    notifyListeners();

    if (_isBrowseMode && _songs.isEmpty && !_isSongsLoading) {
      await loadSongs();
    }
  }

  Future<void> loadQueue() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repository.fetchQueueItems();
    } catch (e) {
      _errorMessage = 'Failed to load queue items: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSongs() async {
    _isSongsLoading = true;
    _songsErrorMessage = null;
    notifyListeners();

    try {
      _songs = await _repository.fetchSongs();
    } catch (e) {
      _songsErrorMessage = 'Failed to load songs: $e';
    } finally {
      _isSongsLoading = false;
      notifyListeners();
    }
  }

  /// Adds a song selected from the Browse display (`songs/{videoId}`)
  /// into the user's queue (`users/{documentId}/queue/{videoId}`).
  /// Returns `false` if the `videoId` is already queued.
  bool addSongToQueue(SongItem song) {
    if (isSongInQueue(song.videoId)) {
      return false;
    }

    _items.add(song.copyWith(addedAt: DateTime.now()));
    notifyListeners();
    return true;
  }

  void addDummyItem(
    String title,
    String channelTitle,
    String duration, {
    String artist = '',
  }) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newItem = QueueItem(
      videoId: 'dummy_$timestamp',
      title: title,
      channelTitle: channelTitle,
      artist: artist,
      channelUrl: '',
      thumbnailUrl: 'https://picsum.photos/seed/$timestamp/300/200',
      duration: duration,
      addedAt: DateTime.now(),
    );
    _items.add(newItem);
    notifyListeners();
  }

  void removeItem(String videoId) {
    _items.removeWhere((item) => item.videoId == videoId);
    notifyListeners();
  }

  void reorderItems(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _items.removeAt(oldIndex);
    _items.insert(newIndex, item);
    notifyListeners();
  }
}
