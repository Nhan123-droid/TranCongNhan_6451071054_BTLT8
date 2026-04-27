import 'package:flutter/material.dart';

import '../controller/auth_controller.dart';
import '../models/user.dart';
import 'login_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({required this.user, required this.authController, super.key});

  final User user;
  final AuthController authController;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    setState(() {
      _loggingOut = true;
    });

    await widget.authController.logout();

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<LoginView>(
        builder: (BuildContext context) =>
            LoginView(authController: widget.authController),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.verified_user, size: 68),
              const SizedBox(height: 12),
              Text(
                'Xin chao, ${widget.user.fullName}',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text('Username: ${widget.user.username}'),
              const SizedBox(height: 4),
              const Text(
                'Dang nhap thanh cong bang SQLite + Remember Me File JSON',
              ),
              const SizedBox(height: 16),
              const Text('MSSV: 6451071054'),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _loggingOut ? null : _logout,
                icon: const Icon(Icons.logout),
                label: Text(_loggingOut ? 'Dang dang xuat...' : 'Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
