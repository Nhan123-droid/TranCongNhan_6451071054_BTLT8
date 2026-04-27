import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/login_state.dart';

class SessionStorage {
  static const String _fileName = 'remember_login.json';

  Future<File> _sessionFile() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = p.join(directory.path, _fileName);
    debugPrint('SessionStorage: file path = $filePath');
    return File(filePath);
  }

  Future<void> save(LoginState loginState) async {
    final File file = await _sessionFile();
    final String jsonData = jsonEncode(loginState.toJson());
    await file.writeAsString(jsonData, flush: true);
    debugPrint('SessionStorage: saved -> $jsonData');
  }

  Future<LoginState?> read() async {
    try {
      final File file = await _sessionFile();
      final bool exists = await file.exists();
      debugPrint('SessionStorage: file exists = $exists');
      if (!exists) {
        return null;
      }

      final String content = await file.readAsString();
      debugPrint('SessionStorage: content = $content');
      if (content.trim().isEmpty) {
        return null;
      }

      final Map<String, dynamic> json =
          jsonDecode(content) as Map<String, dynamic>;
      return LoginState.fromJson(json);
    } catch (e, st) {
      debugPrint('SessionStorage.read error: $e\n$st');
      return null;
    }
  }

  Future<void> clear() async {
    final File file = await _sessionFile();
    if (await file.exists()) {
      await file.delete();
    }
  }
}
