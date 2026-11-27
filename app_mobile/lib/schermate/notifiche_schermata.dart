import 'package:flutter/material.dart';
import '../servizi/notifica_servizio.dart';

class NotificheSchermata extends StatefulWidget {
  const NotificheSchermata({super.key});

  @override
  State<NotificheSchermata> createState() =>
      _NotificheSchermataState();
}

class _NotificheSchermataState
    extends State<NotificheSchermata> {

  final NotificaServizio _notificaServizio =
      NotificaServizio();

  late Future<List<dynamic>> _notificheFuture;

  @override
  void initState() {
    super.initState();

    _notificheFuture =
        _notificaServizio.getNotifiche();
  }

  // Aggiorna la lista delle notifiche
  void _ricarica() {
    setState(() {
      _notificheFuture =
          _notificaServizio.getNotifiche();
    });
  }

  // Segna una notifica come letta
  Future<void> _segnaComeLetta(int id) async {
    try {
      await _notificaServizio.segnaComeLetta(id);

      if (!mounted) return;

      _ricarica();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifica segnata come letta'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Errore: $e',
          ),
        ),
      );
    }
  }

  // Elimina una notifica
  Future<void> _eliminaNotifica(int id) async {
    try {
      await _notificaServizio.eliminaNotifica(id);

      if (!mounted) return;

      _ricarica();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifica eliminata'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Errore: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifiche'),

        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Aggiorna',
            onPressed: _ricarica,
          ),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: _notificheFuture,

        builder: (context, snapshot) {

          // Caricamento
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Errore
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 55,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Errore nel recupero delle notifiche.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 20),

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

          final notifiche =
              snapshot.data ?? [];

          // Nessuna notifica
          if (notifiche.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                _ricarica();
              },

              child: ListView(
                children: const [
                  SizedBox(height: 180),

                  Icon(
                    Icons.notifications_none,
                    size: 75,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 20),

                  Center(
                    child: Text(
                      'Nessuna notifica.',
                      style: TextStyle(
                        fontSize: 17,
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
              itemCount: notifiche.length,

              itemBuilder: (context, index) {
                final notifica =
                    notifiche[index];

                return _costruisciNotifica(
                  notifica,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _costruisciNotifica(
      Map<String, dynamic> notifica) {

    final id =
        notifica['idNotifica'];

    final titolo =
        notifica['titolo']?.toString() ??
        'Notifica';

    final messaggio =
        notifica['messaggio']?.toString() ??
        notifica['descrizione']?.toString() ??
        '';

    final dataOra =
        notifica['dataOra']?.toString() ??
        '';

    /*
     * ATTENZIONE:
     * qui controlliamo diversi possibili nomi
     * per il campo booleano.
     */
    final letta =
        notifica['letta'] == true ||
        notifica['letta']?.toString() == 'true';

    return Card(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),

      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),

        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              backgroundColor:
                  letta
                      ? Colors.grey.shade200
                      : Colors.blue.shade100,

              child: Icon(
                letta
                    ? Icons.notifications_none
                    : Icons.notifications_active,
                color:
                    letta
                        ? Colors.grey
                        : Colors.blue,
              ),
            ),

            // Piccolo punto rosso per notifica non letta
            if (!letta)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),

        title: Row(
          children: [
            Expanded(
              child: Text(
                titolo,
                style: TextStyle(
                  fontWeight:
                      letta
                          ? FontWeight.normal
                          : FontWeight.bold,
                ),
              ),
            ),

            if (!letta)
              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius:
                      BorderRadius.circular(10),
                ),
                child: const Text(
                  'NUOVA',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
          ],
        ),

        subtitle: Padding(
          padding:
              const EdgeInsets.only(top: 6),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              if (messaggio.isNotEmpty)
                Text(
                  messaggio,
                  style: TextStyle(
                    color:
                        letta
                            ? Colors.grey
                            : Colors.black87,
                  ),
                ),

              if (dataOra.isNotEmpty) ...[
                const SizedBox(height: 5),

                Text(
                  dataOra,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ],
          ),
        ),

        // Menu azioni
        trailing: PopupMenuButton<String>(
          onSelected: (azione) {

            if (azione == 'letta' &&
                id != null) {

              _segnaComeLetta(
                int.parse(id.toString()),
              );
            }

            if (azione == 'elimina' &&
                id != null) {

              _eliminaNotifica(
                int.parse(id.toString()),
              );
            }
          },

          itemBuilder: (context) => [
            if (!letta)
              const PopupMenuItem<String>(
                value: 'letta',
                child: Row(
                  children: [
                    Icon(
                      Icons.done,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Text('Segna come letta'),
                  ],
                ),
              ),

            const PopupMenuItem<String>(
              value: 'elimina',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Text('Elimina'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}