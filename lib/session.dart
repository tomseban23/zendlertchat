// session.dart
import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppSession {
  static int? currentUserId;
  static String? currentUsername;

  static final _ready = Completer<void>();
  static Future<void> get ready => _ready.future;

  static Future<void> init() async {
    final storage = const FlutterSecureStorage();
    final idStr = await storage.read(key: 'current_user_id');
    final name = await storage.read(key: 'current_username');

    if (idStr != null) currentUserId = int.tryParse(idStr);
    if (name != null) currentUsername = name;

    if (!_ready.isCompleted) _ready.complete();
  }

  static Future<void> setUser(int userId, String username) async {
    currentUserId = userId;
    currentUsername = username;
    const storage = FlutterSecureStorage();
    await storage.write(key: 'current_user_id', value: '$userId');
    await storage.write(key: 'current_username', value: username);
    if (!_ready.isCompleted) _ready.complete();
  }

  static Future<void> clear() async {
    currentUserId = null;
    currentUsername = null;
    const storage = FlutterSecureStorage();
    await storage.delete(key: 'current_user_id');
    await storage.delete(key: 'current_username');
  }
}
