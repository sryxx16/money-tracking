import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:project_akhir1/pages/login_page.dart';
import 'package:project_akhir1/pages/main_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Force logout untuk testing (bisa dihapus setelah berhassl)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Jika ada user yang login
        if (snapshot.hasData) {
          return const MainPage();
        }

        // Jika tidak ada user yang login
        return const LoginPage();
      },
    );
  }
}
