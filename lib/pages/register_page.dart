
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../state/account_state.dart';
import '../utils/validators.dart';
import 'login_page.dart';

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
  Timer? _loadingTimer;

  // PROSES REGISTRASI
  Future<void> _submit() async {
    if (_loading) return;

    if (!_formKey.currentState!.validate()) return;

    final account = context.read<AccountState>();

    FocusScope.of(context).unfocus();

    final profile = UserProfile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
    );

    setState(() {
      _loading = true;
      _error = null;
    });

    // Pemberitahuan jika registrasi terlalu lama.
    _loadingTimer?.cancel();

    _loadingTimer = Timer(
      const Duration(seconds: 30),
      () {
        if (!mounted || !_loading) return;

        setState(() {
          _error =
              'Registrasi masih diproses. '
              'Pastikan koneksi internet stabil.';
        });
      },
    );

    try {
      debugPrint('[Register] Memulai registrasi');

      final error = await account.register(
        profile,
        _passwordController.text,
      );

      debugPrint('[Register] Proses registrasi selesai');

      if (!mounted) return;

      // Jika registrasi gagal.
      if (error != null) {
        setState(() {
          _error = error;
        });

        return;
      }

      // Pastikan sesi Firebase sudah berakhir.
      if (account.isLoggedIn) {
        await account.logout();
      }

      if (!mounted) return;

      _loadingTimer?.cancel();

      setState(() {
        _error = null;
      });

      // Tampilkan dialog registrasi berhasil.
      await _showSuccessDialog();

      if (!mounted) return;

      // Langsung menuju halaman Login.
      _openLogin(force: true);

    } catch (e) {
      debugPrint('[Register] Error: $e');

      if (!mounted) return;

      setState(() {
        _error =
            'Terjadi kesalahan saat registrasi. '
            'Silakan periksa koneksi dan coba kembali.';
      });
    } finally {
      _loadingTimer?.cancel();

      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // DIALOG REGISTRASI BERHASIL
  Future<void> _showSuccessDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFFFFFAF3),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),

            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3E5D2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 46,
                    color: Color(0xFF61351F),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Registrasi Berhasil!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF352016),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Akun kamu berhasil dibuat. '
                  'Silakan masuk menggunakan email '
                  'dan kata sandi yang telah didaftarkan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: Color(0xFF806B5B),
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF61351F),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),

                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },

                    child: const Text(
                      'Masuk Sekarang',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // NAVIGASI MENUJU LOGIN
  void _openLogin({bool force = false}) {
    if (_loading && !force) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
      (route) => route.isFirst,
    );
  }

  // DEKORASI INPUT
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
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
    );
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();

    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_loading,

      child: Scaffold(
        backgroundColor: const Color(0xFFFAF1E6),

        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                24, 8, 24, 18,
              ),

              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 480,
                ),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,

                    children: [
                      // ILUSTRASI AWAN DAN BINTANG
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

                            // Gambar registrasi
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

                      // INPUT NAMA
                      TextFormField(
                        key: const Key('register_name'),
                        controller: _nameController,
                        enabled: !_loading,

                        textCapitalization:
                            TextCapitalization.words,

                        decoration: _inputDecoration(
                          label: 'Nama',
                          icon: Icons.person_outline_rounded,
                        ),

                        validator: validateNameInput,
                      ),

                      const SizedBox(height: 12),

                      // INPUT EMAIL
                      TextFormField(
                        key: const Key('register_email'),
                        controller: _emailController,
                        enabled: !_loading,

                        keyboardType:
                            TextInputType.emailAddress,

                        decoration: _inputDecoration(
                          label: 'Email',
                          icon: Icons.mail_outline_rounded,
                        ),

                        validator: validateEmailInput,
                      ),

                      const SizedBox(height: 12),

                      // INPUT KATA SANDI
                      TextFormField(
                        key: const Key('register_password'),
                        controller: _passwordController,
                        enabled: !_loading,
                        obscureText: _obscure,

                        decoration: _inputDecoration(
                          label: 'Kata Sandi',
                          icon: Icons.lock_outline_rounded,

                          suffixIcon: IconButton(
                            onPressed: _loading
                                ? null
                                : () {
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
                        ),

                        validator: validatePasswordInput,
                      ),

                      const SizedBox(height: 12),

                      // KONFIRMASI KATA SANDI
                      TextFormField(
                        key: const Key('register_confirm'),
                        controller: _confirmController,
                        enabled: !_loading,
                        obscureText: _obscure,

                        decoration: _inputDecoration(
                          label: 'Konfirmasi Kata Sandi',
                          icon: Icons.lock_reset_rounded,
                        ),

                        validator: (value) =>
                            validateConfirmPassword(
                          value,
                          _passwordController.text,
                        ),
                      ),

                      const SizedBox(height: 17),

                      // PESAN ERROR ATAU STATUS
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: 12,
                          ),

                          child: Container(
                            padding: const EdgeInsets.all(12),

                            decoration: BoxDecoration(
                              color: _loading
                                  ? const Color(0xFFF3E5D2)
                                  : scheme.errorContainer,

                              borderRadius:
                                  BorderRadius.circular(12),
                            ),

                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [
                                Icon(
                                  _loading
                                      ? Icons.info_outline_rounded
                                      : Icons.error_outline_rounded,

                                  color: _loading
                                      ? const Color(0xFF61351F)
                                      : scheme.error,

                                  size: 20,
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.4,
                                      color: _loading
                                          ? const Color(0xFF61351F)
                                          : scheme.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // TOMBOL DAFTAR
                      SizedBox(
                        height: 54,

                        child: FilledButton(
                          key: const Key('register_submit'),

                          onPressed:
                              _loading ? null : _submit,

                          style: FilledButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF61351F),

                            foregroundColor: Colors.white,

                            disabledBackgroundColor:
                                const Color(0xFF916B53),

                            disabledForegroundColor:
                                Colors.white,

                            elevation: 2,

                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(17),
                            ),
                          ),

                          child: _loading
                              ? const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,

                                  children: [
                                    SizedBox(
                                      height: 20,
                                      width: 20,

                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    ),

                                    SizedBox(width: 12),

                                    Text(
                                      'Mendaftarkan akun...',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                    ),
                                  ],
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

                      // NAVIGASI LOGIN
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: [
                          const Text(
                            'Sudah punya akun?',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF352016),
                            ),
                          ),

                          TextButton(
                            onPressed: _loading
                                ? null
                                : () => _openLogin(),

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
      ),
    );
  }
}
