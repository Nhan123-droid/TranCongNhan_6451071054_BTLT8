import 'package:flutter/material.dart';

import '../controller/login_controller.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';
import '../utils/database_helper.dart';
import '../widget/app_text_form_field.dart';
import '../widget/primary_button.dart';
import 'website_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final LoginController _loginController = LoginController();

  bool _isLoading = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    debugPrint('MSSV: ${AppConstants.studentId}');
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    try {
      await DatabaseHelper.instance.database;
    } catch (error) {
      debugPrint('Database init skipped: $error');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    final UserModel? user = await _loginController.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });

    if (user == null) {
      setState(() {
        _errorText = 'Sai email hoặc mật khẩu. Vui lòng thử lại.';
      });
      return;
    }

    debugPrint('MSSV: ${AppConstants.studentId} - Đăng nhập thành công');

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => WebsiteView(user: user),
      ),
    );
  }

  String? _emailValidator(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Vui lòng nhập email';
    }

    final RegExp pattern = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!pattern.hasMatch(text)) {
      return 'Email không hợp lệ';
    }

    return null;
  }

  String? _passwordValidator(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bài 9 - Login SQLite')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          'Màn hình đăng nhập',
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'MSSV: 6451071054',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        AppTextFormField(
                          label: 'Email',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: _emailValidator,
                        ),
                        const SizedBox(height: 12),
                        AppTextFormField(
                          label: 'Password',
                          controller: _passwordController,
                          obscureText: true,
                          validator: _passwordValidator,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tài khoản mẫu: ${AppConstants.demoEmail} / '
                          '${AppConstants.demoPassword}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        if (_errorText != null)
                          Text(
                            _errorText!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        if (_errorText != null) const SizedBox(height: 12),
                        PrimaryButton(
                          text: 'Đăng nhập',
                          isLoading: _isLoading,
                          onPressed: _handleLogin,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
