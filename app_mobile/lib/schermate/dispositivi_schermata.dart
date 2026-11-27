import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../servizi/dispositivo_servizio.dart';

class DispositiviSchermata extends StatefulWidget {
  const DispositiviSchermata({super.key});

  @override
  State<DispositiviSchermata> createState() => _DispositiviSchermataState();
}

class _DispositiviSchermataState extends State<DispositiviSchermata> {
  final DispositivoServizio _servizio = DispositivoServizio();
  late Future<List<dynamic>> _dispositiviFuture;

  @override
  void initState() {
    super.initState();
    _caricaDispositivi();
  }

  void _caricaDispositivi() {
    _dispositiviFuture = _servizio.getDispositivi();
  }

  Future<void> _ricarica() async {
    setState(() {
      _caricaDispositivi();
    });
    await _dispositiviFuture;
  }

  Future<void> _eliminaDispositivo(String macAddress) async {
    final conferma = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminare dispositivo?'),
          content: Text(
            'Vuoi eliminare il dispositivo $macAddress dai dispositivi autorizzati?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annulla'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Elimina'),
            ),
          ],
        );
      },
    );

    if (conferma != true) return;

    try {
      await _servizio.eliminaDispositivo(macAddress);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dispositivo eliminato')),
      );
      await _ricarica();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _mostraAggiungiDispositivo(int conteggioAttuale) async {
    // Controllo limite massimo di 5 dispositivi
    if (conteggioAttuale >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Limite massimo raggiunto (max 5 dispositivi).'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final macController = TextEditingController();
    final nomeController = TextEditingController();
    final targaController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final risultato = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Aggiungi dispositivo'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: macController,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      // Accetta solo numeri 0-9, lettere A-F (case insensitive) e i punti doppi ':'
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9a-fA-F:]')),
                      LengthLimitingTextInputFormatter(17),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'MAC Address',
                      hintText: 'AA:BB:CC:DD:EE:FF',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Inserisci il MAC address';
                      }
                      // Regex corretta per validare esattamente 6 coppie esadecimali divise da ':'
                      final regexMac = RegExp(r'^[0-9A-Fa-f]{2}(:[0-9A-Fa-f]{2}){5}$');
                      if (!regexMac.hasMatch(value.trim())) {
                        return 'Formato errato (es. AA:BB:CC:DD:EE:FF)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nomeController,
                    decoration: const InputDecoration(
                      labelText: 'Nome Dispositivo',
                      hintText: 'Es. Smart Tag Auto',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Inserisci il nome del dispositivo';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: targaController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Targa Veicolo',
                      hintText: 'Es. AB123CD',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Inserisci la targa';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annulla'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Aggiungi'),
            ),
          ],
        );
      },
    );

    if (risultato == true) {
      try {
        await _servizio.aggiungiDispositivo(
          macAddress: macController.text.trim().toUpperCase(),
          nomeDispositivo: nomeController.text.trim(),
          targa: targaController.text.trim().toUpperCase(),
          permesso: true,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dispositivo associato con successo')),
        );
        await _ricarica();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }

    macController.dispose();
    nomeController.dispose();
    targaController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dispositivi autorizzati'),
      ),
      body: RefreshIndicator(
        onRefresh: _ricarica,
        child: FutureBuilder<List<dynamic>>(
          future: _dispositiviFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 150),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Errore nel caricamento dei dispositivi.\n\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              );
            }

            final dispositivi = snapshot.data ?? [];

            return Column(
              children: [
                if (dispositivi.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Dispositivi: ${dispositivi.length}/5',
                        style: TextStyle(
                          color: dispositivi.length >= 5 ? Colors.red : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: dispositivi.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 150),
                            Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    Icon(Icons.bluetooth_disabled, size: 70, color: Colors.grey),
                                    SizedBox(height: 15),
                                    Text(
                                      'Nessun dispositivo autorizzato',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Aggiungi il dispositivo associato al tuo veicolo.',
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: dispositivi.length,
                          itemBuilder: (context, index) {
                            final dispositivo = dispositivi[index];
                            final macAddress = dispositivo['macAddress'] ?? 'MAC non disponibile';
                            final nomeDispositivo = dispositivo['nomeDispositivo'] ?? 'Senza nome';
                            final veicolo = dispositivo['veicolo'];

                            String targa = 'N/D';
                            if (veicolo is Map) {
                              targa = veicolo['targa'] ?? 'N/D';
                            }

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.bluetooth),
                                ),
                                title: Text(
                                  nomeDispositivo,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text('MAC: $macAddress\nVeicolo: $targa'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _eliminaDispositivo(macAddress),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FutureBuilder<List<dynamic>>(
        future: _dispositiviFuture,
        builder: (context, snapshot) {
          final attuali = snapshot.data?.length ?? 0;
          return FloatingActionButton.extended(
            onPressed: () => _mostraAggiungiDispositivo(attuali),
            icon: const Icon(Icons.add),
            label: const Text('Aggiungi'),
          );
        },
      ),
    );
  }
}