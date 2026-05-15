import 'package:flutter/material.dart';
import 'login_screen.dart';

void main() {
  runApp(const BancoNacionApp());
}

class BancoNacionApp extends StatelessWidget {
  const BancoNacionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Banco de la Nación',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF003087)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const LoginScreen(),
    );
  }
}