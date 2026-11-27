import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../servizi/autenticazione_servizio.dart';
import 'home_schermata.dart';
import 'recupera_password_schermata.dart';
import 'registrazione_schermata.dart';


class LoginSchermata extends StatefulWidget {
  const LoginSchermata({super.key});

  @override
  State<LoginSchermata> createState() => _LoginSchermataState();
}

class _LoginSchermataState extends State<LoginSchermata> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final autenticazioneServizio = AutenticazioneServizio();

  bool caricamento = false;
  bool _nascondiPassword = true;
  String? errore;

  Future<void> eseguiLogin() async {
    setState(() {
      caricamento = true;
      errore = null;
    });

    try {
      final successo = await autenticazioneServizio.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!mounted) return;

      if (successo) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeSchermata(),
          ),
        );
      } else {
        setState(() {
          errore = 'Email o password non corretti.';
        });
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Errore durante il login: $e');
      }

      if (!mounted) return;

      setState(() {
        errore = 'Errore di comunicazione con il server.';
      });
    } finally {
      if (mounted) {
        setState(() {
          caricamento = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sicurezza Veicoli'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.directions_car,
                size: 80,
              ),
              const SizedBox(height: 20),
              const Text(
                'Accesso',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: _nascondiPassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _nascondiPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _nascondiPassword = !_nascondiPassword;
                      });
                    },
                  ),
                ),
              ),
              Align(
  alignment: Alignment.centerRight,
  child: TextButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const RecuperaPasswordSchermata(),
        ),
      );
    },
    child: const Text('Password dimenticata?'),
  ),
),
 Align(
  alignment: Alignment.centerRight,
  child: TextButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const RegistrazioneSchermata(),
        ),
      );
    },
    child: const Text('Non sei ancora registrato?'),
  ),
),
              const SizedBox(height: 10),
              if (errore != null)
                Text(
                  errore!,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: caricamento ? null : eseguiLogin,
                  child: caricamento
                      ? const CircularProgressIndicator()
                      : const Text('ACCEDI'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}