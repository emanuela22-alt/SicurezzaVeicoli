import 'package:flutter/material.dart';
import '../servizi/autenticazione_servizio.dart';

class RecuperaPasswordSchermata extends StatefulWidget {
  const RecuperaPasswordSchermata({super.key});

  @override
  State<RecuperaPasswordSchermata> createState() =>
      _RecuperaPasswordSchermataState();
}

class _RecuperaPasswordSchermataState
    extends State<RecuperaPasswordSchermata> {
  final _emailController = TextEditingController();
  final _codiceController = TextEditingController();
  final _nuovaPasswordController = TextEditingController();
  final _authServizio = AutenticazioneServizio();

  bool _codiceInviato = false;
  bool _caricamento = false;
  bool _nascondiPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _codiceController.dispose();
    _nuovaPasswordController.dispose();
    super.dispose();
  }

  //codice via mail
  Future<void> _inviaCodice() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inserisci un indirizzo email.')),
      );
      return;
    }

    setState(() => _caricamento = true);

    try {
      final esito = await _authServizio.richiediCodiceRecupero(email);

      if (!mounted) return;

      if (esito) {
        setState(() => _codiceInviato = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Codice generato! Controlla la tua email!'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email non trovata o errore server.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore di connessione: $e')),
      );
    } finally {
      if (mounted) setState(() => _caricamento = false);
    }
  }

  //Conferma codice e impostaz nuova password
  Future<void> _confermaNuovaPassword() async {
    final email = _emailController.text.trim();
    final codice = _codiceController.text.trim();
    final nuovaPass = _nuovaPasswordController.text;

    if (codice.isEmpty || nuovaPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compila tutti i campi.')),
      );
      return;
    }

    setState(() => _caricamento = true);

    try {
      final esito = await _authServizio.recuperaPassword(
        email: email,
        codice: codice,
        nuovaPassword: nuovaPass,
      );

      if (!mounted) return;

      if (esito) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password aggiornata! Effettua il login.'),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Codice errato o non valido.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore: $e')),
      );
    } finally {
      if (mounted) setState(() => _caricamento = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Password Dimenticata')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              !_codiceInviato
                  ? 'Inserisci la tua email per richiedere il codice di verifica.'
                  : 'Inserisci il codice inviato a ${_emailController.text} e la nuova password.',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            
            // Campo Email (Disabilitato dopo l'invio)
            TextField(
              controller: _emailController,
              enabled: !_codiceInviato,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),

            // Campi mostrati solo dopo aver inviato la mail
            if (_codiceInviato) ...[
              const SizedBox(height: 15),
              TextField(
                controller: _codiceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Codice di verifica OTP',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.pin),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _nuovaPasswordController,
                obscureText: _nascondiPassword,
                decoration: InputDecoration(
                  labelText: 'Nuova Password',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _nascondiPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _nascondiPassword = !_nascondiPassword),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 25),

            // Bottone Dinamico
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _caricamento
                    ? null
                    : (!_codiceInviato ? _inviaCodice : _confermaNuovaPassword),
                child: _caricamento
                    ? const CircularProgressIndicator()
                    : Text(
                        !_codiceInviato
                            ? 'RICHIEDI CODICE'
                            : 'CONFERMA E RIPRISTINA',
                      ),
              ),
            ),

            if (_codiceInviato)
              Center(
                child: TextButton(
                  onPressed: () => setState(() => _codiceInviato = false),
                  child: const Text('Modifica Email / Invia di nuovo'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}