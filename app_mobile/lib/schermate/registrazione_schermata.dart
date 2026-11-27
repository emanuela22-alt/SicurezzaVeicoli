import 'package:flutter/material.dart';

import '../servizi/utente_servizio.dart';

class RegistrazioneSchermata extends StatefulWidget {
  const RegistrazioneSchermata({
    super.key,
  });

  @override
  State<RegistrazioneSchermata> createState() =>
      _RegistrazioneSchermataState();
}

class _RegistrazioneSchermataState extends State<RegistrazioneSchermata> {
  final UtenteServizio _servizio = UtenteServizio();

  final _formKey = GlobalKey<FormState>();

  final _cfController = TextEditingController();
  final _nomeController = TextEditingController();
  final _cognomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _salvataggio = false;
  bool _mostraPassword = false;

  @override
  void dispose() {
    _cfController.dispose();
    _nomeController.dispose();
    _cognomeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _registraUtente() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _salvataggio = true;
    });

    try {
      await _servizio.registraUtente(
        codiceFiscale: _cfController.text.trim().toUpperCase(),
        nome: _nomeController.text.trim(),
        cognome: _cognomeController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Registrazione completata con successo!',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst(
                  'Exception: ',
                  '',
                ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _salvataggio = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registrazione',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,            
          children: [
              const Icon(
                Icons.person_add,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 20),
              const Text(
                'Crea un nuovo account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              // Codice Fiscale
              TextFormField(
                controller: _cfController,
                textCapitalization: TextCapitalization.characters,
                maxLength: 16,
                decoration: const InputDecoration(
                  labelText: 'Codice Fiscale',
                  hintText: 'RSSMRA80A01H501U',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Inserisci il codice fiscale';
                  }
                  if (value.trim().length != 16) {
                    return 'Il codice fiscale deve essere di 16 caratteri';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nome
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  hintText: 'Mario',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Inserisci il nome';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Cognome
              TextFormField(
                controller: _cognomeController,
                decoration: const InputDecoration(
                  labelText: 'Cognome',
                  hintText: 'Rossi',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Inserisci il cognome';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'mario.rossi@email.com',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Inserisci l\'email';
                  }
                  if (!value.contains('@') || !value.contains('.')) {
                    return 'Inserisci un\'email valida';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: _passwordController,
                obscureText: !_mostraPassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _mostraPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _mostraPassword = !_mostraPassword;
                      });
                    },
                  ),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Inserisci la password';
                  }
                  if (value.length < 6) {
                    return 'La password deve contenere almeno 6 caratteri';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),

              // Pulsante Registrati
              ElevatedButton.icon(
                onPressed: _salvataggio ? null : _registraUtente,
                icon: _salvataggio
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.app_registration,
                      ),
                label: Text(
                  _salvataggio ? 'Registrazione...' : 'Registrati',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}