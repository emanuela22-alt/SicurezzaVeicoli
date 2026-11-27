import 'package:flutter/material.dart';
import 'schermate/login_schermata.dart';

void main() {
  runApp(const SicurezzaVeicoliApp());
}

class SicurezzaVeicoliApp extends StatelessWidget {
  const SicurezzaVeicoliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sicurezza Veicoli',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: child,
        );
      },
      home: const LoginSchermata(),
    );
  }
}