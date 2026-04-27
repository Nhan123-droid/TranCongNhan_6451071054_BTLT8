import 'package:flutter/material.dart';

import '../controller/login_controller.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';
import 'login_view.dart';

class WebsiteView extends StatefulWidget {
  const WebsiteView({super.key, required this.user});

  final UserModel user;

  @override
  State<WebsiteView> createState() => _WebsiteViewState();
}

class _WebsiteViewState extends State<WebsiteView> {
  final LoginController _loginController = LoginController();
  String? _launchError;

  @override
  void initState() {
    super.initState();
    _openWebsite();
  }

  Future<void> _openWebsite() async {
    final bool launched = await _loginController.openWebsite();
    if (!mounted || launched) {
      return;
    }

    setState(() {
      _launchError = 'Không mở được website. Vui lòng bấm nút mở lại.';
    });
  }

  Future<void> _logout() async {
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const LoginView(),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập thành công')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Icon(
                  Icons.verified_user_rounded,
                  size: 80,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                Text(
                  'Xin chào ${widget.user.email}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text('MSSV: 6451071054', textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  'Website: ${AppConstants.websiteUrl}',
                  textAlign: TextAlign.center,
                ),
                if (_launchError != null) const SizedBox(height: 12),
                if (_launchError != null)
                  Text(
                    _launchError!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _openWebsite,
                  child: const Text('Mở website'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _logout,
                  child: const Text('Đăng xuất'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
