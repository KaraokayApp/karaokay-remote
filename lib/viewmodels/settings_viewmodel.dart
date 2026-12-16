import 'package:flutter/foundation.dart';

class SettingsViewModel extends ChangeNotifier {
  bool _isSignedIn = false;
  String? _userName;
  String? _userEmail;
  bool _isDarkMode = false;
  String? _karaokeId;

  bool get isSignedIn => _isSignedIn;
  String get userName => _userName ?? 'Guest User';
  String? get userEmail => _userEmail;
  bool get isDarkMode => _isDarkMode;
  String? get karaokeId => _karaokeId;
  bool get isConnectedToKaraoke => _karaokeId != null && _karaokeId!.isNotEmpty;

  void toggleTheme(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  void connectKaraoke(String uniqueId) {
    if (uniqueId.trim().isNotEmpty) {
      _karaokeId = uniqueId.trim();
      notifyListeners();
    }
  }

  void disconnectKaraoke() {
    _karaokeId = null;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    // Simulate optional Google Sign-In
    _isSignedIn = true;
    _userName = 'Karaoke Enthusiast';
    _userEmail = 'user@example.com';
    notifyListeners();
  }

  Future<void> logout() async {
    _isSignedIn = false;
    _userName = null;
    _userEmail = null;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    _isSignedIn = false;
    _userName = null;
    _userEmail = null;
    notifyListeners();
  }
}
