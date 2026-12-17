import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/main_shell.dart';
import 'pages/welcome_page.dart';
import 'state/account_state.dart';

/// Menentukan halaman awal dari status login. Saat Firebase dipasang,
/// isi ini diganti StreamBuilder dari authStateChanges().
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.select<AccountState, bool>((s) => s.isLoggedIn);
    return loggedIn ? const MainShell() : const WelcomePage();
  }
}