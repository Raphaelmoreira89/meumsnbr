/**
 * © cmdesenvolvimento
 * Site: https://cmdesenvolvimento-5b6eb.web.app/
 */
import 'package:flutter/material.dart';
import 'login_page.dart';

void main() {
  runApp(const MsnApp());
}

class MsnApp extends StatelessWidget {
  const MsnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MSNBR - cmdesenvolvimento',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0078D7),
          primary: const Color(0xFF0078D7),
        ),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
