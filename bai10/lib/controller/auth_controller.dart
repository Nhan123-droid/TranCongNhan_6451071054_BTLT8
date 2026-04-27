import 'package:flutter/foundation.dart';

import '../models/login_state.dart';
import '../models/user.dart';
import '../utils/database_helper.dart';
import '../utils/session_storage.dart';

class AuthController {
  AuthController({
    DatabaseHelper? databaseHelper,
    SessionStorage? sessionStorage,
  }) : _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
       _sessionStorage = sessionStorage ?? SessionStorage();

  final DatabaseHelper _databaseHelper;
  final SessionStorage _sessionStorage;

  Future<User?> login({
    required String username,
    required String password,
    required bool rememberMe,
  }) async {
    final User? user = await _databaseHelper.findUserByCredentials(
      username: username,
      password: password,
    );
    if (user == null) {
      return null;
    }

    if (rememberMe) {
      await _sessionStorage.save(
        LoginState(isLoggedIn: true, userId: user.id, username: user.username),
      );
    } else {
      await _sessionStorage.clear();
    }

    debugPrint('MSSV:6451071054 - Login success (${user.username})');
    return user;
  }

  Future<User?> tryAutoLogin() async {
    try {
      final LoginState? loginState = await _sessionStorage.read();
      debugPrint('tryAutoLogin: loginState = $loginState');
      if (loginState == null || !loginState.isLoggedIn) {
        debugPrint('tryAutoLogin: no saved session, skip auto-login');
        return null;
      }

      debugPrint('tryAutoLogin: looking up userId=${loginState.userId}');
      final User? user = await _databaseHelper.findUserById(loginState.userId);
      if (user == null) {
        debugPrint('tryAutoLogin: user not found in DB, clearing session');
        await _sessionStorage.clear();
        return null;
      }

      debugPrint('MSSV:6451071054 - Auto login (${user.username})');
      return user;
    } catch (e, st) {
      debugPrint('tryAutoLogin error: $e\n$st');
      return null;
    }
  }

  Future<void> logout() async {
    await _sessionStorage.clear();
    debugPrint('MSSV:6451071054 - Logout success');
  }
}
