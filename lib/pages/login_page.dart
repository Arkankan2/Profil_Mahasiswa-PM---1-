import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../state/account_state.dart';
import '../storage/settings_storage.dart';
import '../utils/app_color.dart';
import '../utils/validators.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool loginSuccess = false;
  String message = '';
  bool _isLoading = false;

  int failedAttempts = 0;

  @override
  void initState() {
    super.initState();
    _loadLastEmail();
  }

  Future<void> _loadLastEmail() async {
    final email = await SettingsStorage().getLastEmail();
    if (!mounted || email == null) return;
    emailController.text = email;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submitLogin() async {
    final isValid = formKey.currentState!.validate();
    if (!isValid) {
      setState(() {
        loginSuccess = false;
        message = '';
      });
      return;
    }

    final account = context.read<AccountState>();
    final email = emailController.text.trim();

    setState(() => _isLoading = true);
    final error = await account.login(email, passwordController.text);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      loginSuccess = error == null;
      message = error ?? '';
      if (error != null) {
        failedAttempts++;
      }
    });
    if (error != null) return;

    SettingsStorage().setLastEmail(email);
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _forgotPassword() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan email terlebih dahulu')),
      );
      return;
    }

    try {
      await AuthService().sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tautan pengaturan ulang kata sandi telah dikirim'),
        ),
      );
    } on fb.FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthService.messageFor(e))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }

  void resetLogin() {
    formKey.currentState?.reset();
    emailController.clear();
    passwordController.clear();
    setState(() {
      message = '';
      loginSuccess = false;
      failedAttempts = 0;
      obscurePassword = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Colors.black : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              color: cardColor,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: isDark
                    ? const BorderSide(color: Color(0xFF333333))
                    : BorderSide.none,
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      const Icon(
                        Icons.login,
                        size: 64,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Masuk ke Akun',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                      ),
                      const SizedBox(height: 24),

                      // Field Email
                      TextFormField(
                        controller: emailController,
                        style: TextStyle(color: textColor),
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          labelStyle: TextStyle(color: subtextColor),
                          prefixIcon: Icon(
                            Icons.email,
                            color: isDark ? Colors.white70 : null,
                          ),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) return 'Email wajib diisi';
                          if (!text.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Field Kata Sandi
                      TextFormField(
                        controller: passwordController,
                        style: TextStyle(color: textColor),
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Kata Sandi',
                          labelStyle: TextStyle(color: subtextColor),
                          prefixIcon: Icon(
                            Icons.lock,
                            color: isDark ? Colors.white70 : null,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: isDark ? Colors.white70 : null,
                            ),
                          ),
                        ),
                        validator: validatePasswordInput,
                      ),
                      const SizedBox(height: 8),

                      // Lupa Kata Sandi
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _forgotPassword,
                          child: const Text(
                            'Lupa kata sandi?',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tombol Masuk
                      ElevatedButton(
                        onPressed: _isLoading ? null : submitLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 12,
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Masuk',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                      const SizedBox(height: 8),

                      // Tombol Reset Login
                      TextButton.icon(
                        onPressed: resetLogin,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset Login'),
                      ),

                      // Tampilan Pesan Status Login
                      if (message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: loginSuccess ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                      // Tampilan Jumlah Percobaan Gagal
                      if (failedAttempts > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Percobaan gagal: $failedAttempts',
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),

                      const SizedBox(height: 16),

                      // Navigasi ke Halaman Register
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Belum memiliki akun?',
                            style: TextStyle(color: subtextColor),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegisterPage(),
                                ),
                              );
                            },
                            child: const Text(
                              'Daftar',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ],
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
