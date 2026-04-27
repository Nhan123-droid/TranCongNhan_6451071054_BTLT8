import 'package:url_launcher/url_launcher.dart';

import '../models/user_model.dart';
import '../utils/app_constants.dart';
import '../utils/database_helper.dart';

class LoginController {
  LoginController({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    final String normalizedPassword = password.trim();

    return _databaseHelper.login(
      email: normalizedEmail,
      password: normalizedPassword,
    );
  }

  Future<bool> openWebsite() async {
    final Uri uri = Uri.parse(AppConstants.websiteUrl);

    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
