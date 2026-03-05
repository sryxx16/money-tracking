import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:project_akhir1/pages/auth_gate.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase sekali saja
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Untuk testing, bisa di-comment jika tidak diperlukan
  // await FirebaseAuth.instance.signOut();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Money Tracker',
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),
      home: const AuthGate(),
    );
  }
}
