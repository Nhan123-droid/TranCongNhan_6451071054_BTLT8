import 'package:flutter/material.dart';

import '../controller/auth_controller.dart';
import '../models/user.dart';
import 'home_view.dart';
import 'login_view.dart';

class AppRootView extends StatefulWidget {
  const AppRootView({super.key});

  @override
  State<AppRootView> createState() => _AppRootViewState();
}

class _AppRootViewState extends State<AppRootView> {
  late final AuthController _authController;
  late final Future<User?> _initialUserFuture;

  @override
  void initState() {
    super.initState();
    _authController = AuthController();
    _initialUserFuture = _authController.tryAutoLogin();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _initialUserFuture,
      builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Dang kiem tra trang thai dang nhap...'),
                  SizedBox(height: 8),
                  Text('MSSV: 6451071054'),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          debugPrint('AppRootView FutureBuilder error: ${snapshot.error}\n${snapshot.stackTrace}');
        }

        if (snapshot.hasData) {
          return HomeView(
            user: snapshot.data!,
            authController: _authController,
          );
        }

        return LoginView(authController: _authController);
      },
    );
  }
}
