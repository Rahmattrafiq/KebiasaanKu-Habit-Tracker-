
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../storage/settings_storage.dart';
import '../utils/validators.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _settings = SettingsStorage();

  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLastEmail();
  }

  Future<void> _loadLastEmail() async {
    final email = await _settings.getLastEmail();
    if (!mounted || email == null) return;
    _emailController.text = email;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final account = context.read<AccountState>();
    final navigator = Navigator.of(context);
    final email = _emailController.text.trim();

    setState(() {
      _loading = true;
      _error = null;
    });

    final error = await account.login(
      email,
      _passwordController.text,
    );

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }

    _settings.setLastEmail(email);
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF1E6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF1E6),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // ILUSTRASI DENGAN LATAR AWAN
                    SizedBox(
                      height: 165,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Awan kiri
                          Positioned(
                            left: 12,
                            top: 30,
                            child: Icon(
                              Icons.cloud_rounded,
                              size: 75,
                              color: const Color(0xFFE8D5C2)
                                  .withValues(alpha: 0.65),
                            ),
                          ),

                          // Awan kanan
                          Positioned(
                            right: 12,
                            top: 12,
                            child: Icon(
                              Icons.cloud_rounded,
                              size: 95,
                              color: const Color(0xFFEEDCCB)
                                  .withValues(alpha: 0.8),
                            ),
                          ),

                          // Awan kecil
                          Positioned(
                            left: 75,
                            bottom: 12,
                            child: Icon(
                              Icons.cloud_rounded,
                              size: 55,
                              color: const Color(0xFFF0DFD0)
                                  .withValues(alpha: 0.8),
                            ),
                          ),

                          // Gambar mahasiswa
                          Image.asset(
                            'assets/images/welcome_students.png',
                            width: 220,
                            height: 160,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // JUDUL
                    const Text(
                      'Selamat datang\nkembali',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 29,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                        color: Color(0xFF352016),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // DESKRIPSI
                    Text(
                      'Masuk untuk melanjutkan kebiasaanmu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // EMAIL
                    TextFormField(
                      key: const Key('login_email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(
                          Icons.mail_outline_rounded,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 19,
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFFE4D5C8),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFF61351F),
                            width: 1.6,
                          ),
                        ),
                      ),
                      validator: validateEmailInput,
                    ),

                    const SizedBox(height: 14),

                    // PASSWORD
                    TextFormField(
                      key: const Key('login_password'),
                      controller: _passwordController,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi',
                        prefixIcon: const Icon(
                          Icons.lock_outline_rounded,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscure = !_obscure;
                            });
                          },
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 19,
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFFE4D5C8),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFF61351F),
                            width: 1.6,
                          ),
                        ),
                      ),
                      validator: validatePasswordInput,
                    ),

                    // LUPA PASSWORD
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Fitur lupa kata sandi segera hadir',
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          'Lupa kata sandi?',
                          style: TextStyle(
                            color: Color(0xFF61351F),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    // ERROR
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          _error!,
                          style: TextStyle(color: scheme.error),
                        ),
                      ),

                    const SizedBox(height: 4),

                    // TOMBOL MASUK
                    SizedBox(
                      height: 56,
                      child: FilledButton(
                        key: const Key('login_submit'),
                        onPressed: _loading ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF61351F),
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Masuk',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // DAFTAR AKUN
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Belum punya akun?',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF352016),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RegisterPage(),
                              ),
                            );
                          },
                          child: const Text(
                            'Daftar',
                            style: TextStyle(
                              color: Color(0xFF61351F),
                              fontWeight: FontWeight.w700,
                            ),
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
    );
  }
}
