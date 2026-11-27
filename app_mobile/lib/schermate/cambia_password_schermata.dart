
import 'package:flutter/material.dart';
import '../servizi/utente_servizio.dart';

class CambiaPasswordSchermata extends StatefulWidget {
  const CambiaPasswordSchermata({super.key});

  @override
  State<CambiaPasswordSchermata> createState() =>
      _CambiaPasswordSchermataState();
}

class _CambiaPasswordSchermataState
    extends State<CambiaPasswordSchermata> {

  final _formKey = GlobalKey<FormState>();

  final _passwordAttualeController =
      TextEditingController();

  final _nuovaPasswordController =
      TextEditingController();

  final _confermaPasswordController =
      TextEditingController();

  final UtenteServizio _utenteServizio =
      UtenteServizio();

  bool _caricamento = false;

  @override
  void dispose() {
    _passwordAttualeController.dispose();
    _nuovaPasswordController.dispose();
    _confermaPasswordController.dispose();
    super.dispose();
  }

  Future<void> _cambiaPassword() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _caricamento = true;
    });

    try {

      await _utenteServizio.cambiaPassword(
        passwordAttuale:
            _passwordAttualeController.text,
        nuovaPassword:
            _nuovaPasswordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password modificata con successo',
          ),
        ),
      );

      Navigator.pop(context);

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
          _caricamento = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cambia password'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [

              const Icon(
                Icons.lock,
                size: 70,
                color: Colors.blue,
              ),

              const SizedBox(height: 20),

              const Text(
                'Modifica la password del tuo account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              TextFormField(
                controller:
                    _passwordAttualeController,

                obscureText: true,

                decoration: const InputDecoration(
                  labelText: 'Password attuale',
                  border: OutlineInputBorder(),
                  prefixIcon:
                      Icon(Icons.lock_outline),
                ),

                validator: (value) {

                  if (value == null ||
                      value.isEmpty) {
                    return 'Inserisci la password attuale';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller:
                    _nuovaPasswordController,

                obscureText: true,

                decoration: const InputDecoration(
                  labelText: 'Nuova password',
                  border: OutlineInputBorder(),
                  prefixIcon:
                      Icon(Icons.lock),
                ),

                validator: (value) {

                  if (value == null ||
                      value.isEmpty) {
                    return 'Inserisci una nuova password';
                  }

                  if (value.length < 6) {
                    return 'La password deve avere almeno 6 caratteri';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller:
                    _confermaPasswordController,

                obscureText: true,

                decoration: const InputDecoration(
                  labelText: 'Conferma nuova password',
                  border: OutlineInputBorder(),
                  prefixIcon:
                      Icon(Icons.lock),
                ),

                validator: (value) {

                  if (value == null ||
                      value.isEmpty) {
                    return 'Conferma la nuova password';
                  }

                  if (value !=
                      _nuovaPasswordController.text) {
                    return 'Le password non coincidono';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed:
                    _caricamento
                        ? null
                        : _cambiaPassword,

                icon: _caricamento
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save),

                label: Text(
                  _caricamento
                      ? 'Modifica...'
                      : 'Cambia password',
                ),

                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(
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