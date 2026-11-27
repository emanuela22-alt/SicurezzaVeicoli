import 'package:flutter/material.dart';

import '../servizi/evento_servizio.dart';

class EventiSchermata extends StatefulWidget {
  const EventiSchermata({super.key});

  @override
  State<EventiSchermata> createState() =>
      _EventiSchermataState();
}

class _EventiSchermataState
    extends State<EventiSchermata> {

  final EventoServizio _eventoServizio =
      EventoServizio();

  late Future<List<dynamic>> _eventiFuture;

  @override
  void initState() {
    super.initState();

    _eventiFuture =
        _eventoServizio.getEventi();
  }

  void _ricarica() {
    setState(() {
      _eventiFuture =
          _eventoServizio.getEventi();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Storico Eventi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Aggiorna',
            onPressed: _ricarica,
          ),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: _eventiFuture,

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 50,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Errore nel recupero degli eventi.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton.icon(
                      onPressed: _ricarica,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Riprova'),
                    ),
                  ],
                ),
              ),
            );
          }

          final eventi = snapshot.data ?? [];

          if (eventi.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                _ricarica();
              },

              child: ListView(
                children: const [
                  SizedBox(height: 180),

                  Icon(
                    Icons.event_available,
                    size: 70,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 20),

                  Center(
                    child: Text(
                      'Nessun evento registrato.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _ricarica();
            },

            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: eventi.length,

              itemBuilder: (context, index) {

                final evento = eventi[index];

                return _costruisciEvento(evento);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _costruisciEvento(
      Map<String, dynamic> evento) {

    final id = evento['idEvento'];

    final tipo =
        evento['tipoEvento']?.toString() ??
        'Evento';

    final dataOra =
        evento['dataOra']?.toString() ??
        'Data non disponibile';

    final veicolo =
        evento['veicolo'];

    String targa = 'N/D';

    if (veicolo is Map<String, dynamic>) {
      targa =
          veicolo['targa']?.toString() ?? 'N/D';
    }

    IconData icona;
    Color colore;

    final tipoMinuscolo =
        tipo.toLowerCase();

    if (tipoMinuscolo.contains('movimento')) {
      icona = Icons.directions_car;
      colore = Colors.orange;
    } else if (tipoMinuscolo.contains('acceso') ||
        tipoMinuscolo.contains('motore')) {
      icona = Icons.key;
      colore = Colors.red;
    } else if (tipoMinuscolo.contains('spento')) {
      icona = Icons.power_settings_new;
      colore = Colors.green;
    } else {
      icona = Icons.warning;
      colore = Colors.blue;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),

      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              colore.withValues(alpha: 0.15),

          child: Icon(
            icona,
            color: colore,
          ),
        ),

        title: Text(
          tipo,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            const SizedBox(height: 4),

            Text(
              'Veicolo: $targa',
            ),

            Text(
              'Data: $dataOra',
            ),

            if (id != null)
              Text(
                'ID evento: $id',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
          ],
        ),

        isThreeLine: true,
      ),
    );
  }
}