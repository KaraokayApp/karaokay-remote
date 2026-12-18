import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/repositories/pairing_repository.dart';
import '../data/services/remote_session.dart';

class SettingsViewModel extends ChangeNotifier {
  final RemoteSession _session = RemoteSession.instance;
  final PairingRepository _pairingRepository = PairingRepository();

  bool _isPairing = false;
  String? _pairingError;
  bool _isDarkMode = false;

  SettingsViewModel() {
    _session.addListener(_onSessionChanged);
    _onSessionChanged();
  }

  bool get isSignedIn {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && !user.isAnonymous;
  }
  String get userName =>
      _session.remoteName.isEmpty ? 'Remote User' : _session.remoteName;
  String? get userEmail => FirebaseAuth.instance.currentUser?.email ??
      FirebaseAuth.instance.currentUser?.displayName;
  bool get isDarkMode => _isDarkMode;
  String? get karaokeId => _session.hostUid;
  bool get isConnectedToKaraoke => _session.isConnected;
  bool get isPairing => _isPairing;
  String? get pairingError => _pairingError;

  void _onSessionChanged() {
    notifyListeners();
  }

  void toggleTheme(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  Future<bool> connectKaraoke(String uniqueId) async {
    final id = uniqueId.trim();
    if (id.isEmpty) return false;

    _isPairing = true;
    _pairingError = null;
    notifyListeners();

    try {
      final approved = await _pairingRepository.requestAndWait(
        id,
        _session.remoteName,
      );
      if (!approved) {
        _pairingError = 'Pairing timed out. Make sure the host app is open.';
        _isPairing = false;
        notifyListeners();
        return false;
      }
      await _session.connect(id);
      _isPairing = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (e is FirebaseException && e.code == 'permission-denied') {
        _pairingError =
            'Permission denied. Deploy the latest Firestore rules and confirm anonymous auth is enabled.';
      } else {
        _pairingError = 'Connection failed: $e';
      }
      _isPairing = false;
      notifyListeners();
      return false;
    }
  }

  void disconnectKaraoke() {
    _session.disconnect();
  }

  Future<void> updateRemoteName(String name) async {
    await _session.updateRemoteName(name);
  }

  Future<void> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn(scopes: ['email']).signIn();
      if (googleUser == null) return;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      debugPrint('Google sign-in failed: $e');
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await logout();
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }
}
