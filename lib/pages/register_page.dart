
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../state/account_state.dart';
import '../utils/validators.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final account = context.read<AccountState>();
    final navigator = Navigator.of(context);

    final profile = UserProfile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
    );

    setState(() {
      _loading = true;
      _error = null;
    });

    final error = await account.register(
      profile,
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

    navigator.popUntil((route) => route.isFirst);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF1E6),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // ILUSTRASI DENGAN AWAN DAN BINTANG
                    SizedBox(
                      height: 155,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [

                          // Awan kiri
                          Positioned(
                            left: 12,
                            top: 25,
                            child: Icon(
                              Icons.cloud_rounded,
                              size: 70,
                              color: const Color(0xFFE8D5C2)
                                  .withValues(alpha: 0.75),
                            ),
                          ),

                          // Awan kanan
                          Positioned(
                            right: 12,
                            top: 8,
                            child: Icon(
                              Icons.cloud_rounded,
                              size: 85,
                              color: const Color(0xFFEEDCCB)
                                  .withValues(alpha: 0.85),
                            ),
                          ),

                          // Awan kecil
                          Positioned(
                            left: 75,
                            bottom: 4,
                            child: Icon(
                              Icons.cloud_rounded,
                              size: 45,
                              color: const Color(0xFFF0DFD0)
                                  .withValues(alpha: 0.8),
                            ),
                          ),

                          // Bintang kiri atas
                          const Positioned(
                            left: 48,
                            top: 12,
                            child: Icon(
                              Icons.auto_awesome,
                              size: 19,
                              color: Color(0xFFE8B94F),
                            ),
                          ),

                          // Bintang kanan
                          const Positioned(
                            right: 42,
                            top: 35,
                            child: Icon(
                              Icons.auto_awesome,
                              size: 15,
                              color: Color(0xFFDDAA63),
                            ),
                          ),

                          // Bintang kecil bawah
                          const Positioned(
                            left: 105,
                            bottom: 13,
                            child: Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: Color(0xFFE8B94F),
                            ),
                          ),

                          // GAMBAR REGISTER
                          Image.asset(
                            'assets/images/Register.png',
                            width: 185,
                            height: 150,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 5),

                    // JUDUL
                    const Text(
                      'Buat akun baru',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Color(0xFF352016),
                      ),
                    ),

                    const SizedBox(height: 7),

                    // DESKRIPSI
                    Text(
                      'Mulai perjalanan kebiasaanmu hari ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // NAMA
                    TextFormField(
                      key: const Key('register_name'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,

                      decoration: InputDecoration(
                        labelText: 'Nama',
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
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

                      validator: validateNameInput,
                    ),

                    const SizedBox(height: 12),

                    // EMAIL
                    TextFormField(
                      key: const Key('register_email'),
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
                          vertical: 16,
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

                    const SizedBox(height: 12),

                    // PASSWORD
                    TextFormField(
                      key: const Key('register_password'),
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
                          vertical: 16,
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

                    const SizedBox(height: 12),

                    // KONFIRMASI PASSWORD
                    TextFormField(
                      key: const Key('register_confirm'),
                      controller: _confirmController,
                      obscureText: _obscure,

                      decoration: InputDecoration(
                        labelText: 'Konfirmasi Kata Sandi',
                        prefixIcon: const Icon(
                          Icons.lock_reset_rounded,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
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

                      validator: (value) => validateConfirmPassword(
                        value,
                        _passwordController.text,
                      ),
                    ),

                    const SizedBox(height: 17),

                    // ERROR
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          _error!,
                          style: TextStyle(color: scheme.error),
                        ),
                      ),

                    // TOMBOL DAFTAR
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        key: const Key('register_submit'),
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
                                'Daftar',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // KEMBALI KE LOGIN
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Sudah punya akun?',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF352016),
                          ),
                        ),

                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'Masuk',
                            style: TextStyle(
                              fontSize: 14,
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
