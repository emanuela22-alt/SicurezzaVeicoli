import 'package:flutter/material.dart';

import '../servizi/veicolo_servizio.dart';

class AggiungiVeicoloSchermata extends StatefulWidget {
  const AggiungiVeicoloSchermata({
    super.key,
  });

  @override
  State<AggiungiVeicoloSchermata> createState() =>
      _AggiungiVeicoloSchermataState();
}

class _AggiungiVeicoloSchermataState
    extends State<AggiungiVeicoloSchermata> {

  final VeicoloServizio _servizio =
      VeicoloServizio();

  final _formKey =
      GlobalKey<FormState>();

  final _targaController =
      TextEditingController();

  final _marcaController =
      TextEditingController();

  final _modelloController =
      TextEditingController();

  bool _salvataggio = false;

  @override
  void dispose() {
    _targaController.dispose();
    _marcaController.dispose();
    _modelloController.dispose();
    super.dispose();
  }

  Future<void> _salvaVeicolo() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _salvataggio = true;
    });

    try {

      await _servizio.aggiungiVeicolo(
        targa: _targaController.text
            .trim()
            .toUpperCase(),

        marca: _marcaController.text
            .trim(),

        modello: _modelloController.text
            .trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Veicolo aggiunto con successo',
          ),
        ),
      );

      Navigator.pop(context, true);

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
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
          'Aggiungi veicolo',
        ),
      ),

      body: SingleChildScrollView(

        padding:
            const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [

              const Icon(
                Icons.directions_car,
                size: 80,
                color: Colors.blue,
              ),

              const SizedBox(height: 20),

              const Text(
                'Inserisci i dati del veicolo',
                textAlign:
                    TextAlign.center,

                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              TextFormField(

                controller:
                    _targaController,

                textCapitalization:
                    TextCapitalization.characters,

                decoration:
                    const InputDecoration(
                  labelText: 'Targa',
                  hintText: 'AB123CD',
                  prefixIcon:
                      Icon(Icons.confirmation_number),
                  border:
                      OutlineInputBorder(),
                ),

                validator: (value) {

                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Inserisci la targa';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(

                controller:
                    _marcaController,

                decoration:
                    const InputDecoration(
                  labelText: 'Marca',
                  hintText: 'Fiat',
                  prefixIcon:
                      Icon(Icons.business),
                  border:
                      OutlineInputBorder(),
                ),

                validator: (value) {

                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Inserisci la marca';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(

                controller:
                    _modelloController,

                decoration:
                    const InputDecoration(
                  labelText: 'Modello',
                  hintText: 'Panda',
                  prefixIcon:
                      Icon(Icons.directions_car),
                  border:
                      OutlineInputBorder(),
                ),

                validator: (value) {

                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Inserisci il modello';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(

                onPressed:
                    _salvataggio
                        ? null
                        : _salvaVeicolo,

                icon: _salvataggio
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.save,
                      ),

                label: Text(
                  _salvataggio
                      ? 'Salvataggio...'
                      : 'Aggiungi veicolo',
                ),

                style:
                    ElevatedButton.styleFrom(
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