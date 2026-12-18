import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/user_profile.dart';
import 'pages/main_shell.dart';
import 'pages/welcome_page.dart';
import 'services/auth_service.dart';

/// Menentukan halaman awal dari status login Firebase. Sesi yang tersimpan
/// dipulihkan otomatis, sehingga pengguna tetap masuk setelah aplikasi dibuka ulang.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<UserProfile?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<AuthService>().authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data != null ? const MainShell() : const WelcomePage();
      },
    );
  }
}