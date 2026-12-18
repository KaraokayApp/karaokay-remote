import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RemoteSession extends ChangeNotifier {
  RemoteSession._();

  static final RemoteSession instance = RemoteSession._();

  static const _hostUidKey = 'remote_host_uid';
  static const _remoteNameKey = 'remote_name';

  String? _hostUid;
  String _remoteName = '';
  bool _loaded = false;

  String? get hostUid => _hostUid;
  String get remoteName => _remoteName;
  bool get isConnected => _hostUid != null && _hostUid!.isNotEmpty;
  String? get remoteUid => FirebaseAuth.instance.currentUser?.uid;

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _hostUid = prefs.getString(_hostUidKey);
    _remoteName = prefs.getString(_remoteNameKey) ?? '';
    _loaded = true;
    notifyListeners();
  }

  Future<void> connect(String hostUid, {String? remoteName}) async {
    final prefs = await SharedPreferences.getInstance();
    _hostUid = hostUid.trim();
    if (remoteName != null && remoteName.trim().isNotEmpty) {
      _remoteName = remoteName.trim();
      await prefs.setString(_remoteNameKey, _remoteName);
    }
    await prefs.setString(_hostUidKey, _hostUid!);
    notifyListeners();
  }

  Future<void> disconnect() async {
    final prefs = await SharedPreferences.getInstance();
    _hostUid = null;
    await prefs.remove(_hostUidKey);
    notifyListeners();
  }

  Future<void> updateRemoteName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    _remoteName = name.trim();
    await prefs.setString(_remoteNameKey, _remoteName);
    notifyListeners();
  }
}
