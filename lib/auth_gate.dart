import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/user_profile.dart';
import 'pages/main_shell.dart';
import 'pages/welcome_page.dart';
import 'services/auth_service.dart';
import 'state/account_state.dart';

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
    final account = context.watch<AccountState>();

    return StreamBuilder<UserProfile?>(
      stream: _stream,
      builder: (context, snapshot) {

        // Selama registrasi, jangan masuk Dashboard.
        if (account.isRegistering) {
          return const WelcomePage();
        }

        // Menunggu status autentikasi Firebase.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Menampilkan pesan jika stream mengalami error.
        if (snapshot.hasError) {
          return const WelcomePage();
        }

        // Dashboard hanya untuk pengguna yang sudah login.
        if (snapshot.data != null && account.isLoggedIn) {
          return const MainShell();
        }

        // Pengguna belum login.
        return const WelcomePage();
      },
    );
  }
}
