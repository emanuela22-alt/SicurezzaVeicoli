import 'dart:async'; // Aggiunto per gestire il Timer in background
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../servizi/autenticazione_servizio.dart';
import '../servizi/veicolo_servizio.dart';
import '../servizi/posizione_servizio.dart';
import '../servizi/notifica_servizio.dart';
import '../servizi/dispositivo_servizio.dart';
import '../servizi/area_sicura_servizio.dart';

import 'mappa_schermata.dart';
import 'aggiungi_veicolo_schermata.dart';
import 'notifiche_schermata.dart';
import 'cambia_password_schermata.dart';
import 'eventi_schermata.dart';
import 'login_schermata.dart';
import 'dispositivi_schermata.dart';

class HomeSchermata extends StatefulWidget {
  const HomeSchermata({super.key});

  @override
  State<HomeSchermata> createState() => _HomeSchermataState();
}

class _HomeSchermataState extends State<HomeSchermata> {
  int _indiceSelezionato = 0;
  int _numeroNotificheNonLette = 0;
  Timer? _notificheTimer; // Timer per il polling in tempo reale

  final NotificaServizio _notificaServizio = NotificaServizio();
  final AutenticazioneServizio _authServizio = AutenticazioneServizio();
  final VeicoloServizio _veicoloServizio = VeicoloServizio();
  final PosizioneServizio _posizioneServizio = PosizioneServizio(); 
  final DispositivoServizio _dispositivoServizio = DispositivoServizio();
  final AreaSicuraServizio _areaSicuraServizio = AreaSicuraServizio();

  @override
  void initState() {
    super.initState();
    _caricaNumeroNotifiche();
    
    // Controlla automaticamente ogni 5 secondi se ci sono nuove notifiche dal backend
    _notificheTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _caricaNumeroNotifiche();
    });
  }

  @override
  void dispose() {
    _notificheTimer?.cancel(); // Cancella il timer quando si esce dalla schermata per evitare memory leak
    super.dispose();
  }

  Future<void> _caricaNumeroNotifiche() async {
    try {
      final notifiche = await _notificaServizio.getNotificheNonLette();
      if (!mounted) return;

      // Aggiorna la UI solo se il numero di notifiche è effettivamente cambiato
      if (_numeroNotificheNonLette != notifiche.length) {
        setState(() {
          _numeroNotificheNonLette = notifiche.length;
        });
      }
    } catch (e) {
      debugPrint('Errore durante il recupero delle notifiche: $e');
    }
  }

  Future<void> _mostraDialogNuovaArea() async {
    final veicoli = await _veicoloServizio.getIMieiVeicoli();

    if (!mounted) return;

    if (veicoli.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Non hai veicoli associati al tuo account.'),
        ),
      );
      return;
    }

    String? targaSelezionata = veicoli.first['targa']?.toString();

    final risultato = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final latitudineController = TextEditingController();
        final longitudineController = TextEditingController();
        final raggioController = TextEditingController(text: '100');

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nuova Area Sicura'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: targaSelezionata,
                      decoration: const InputDecoration(
                        labelText: 'Veicolo',
                        prefixIcon: Icon(Icons.directions_car),
                      ),
                      items: veicoli.map((veicolo) {
                        final targa = veicolo['targa'].toString();
                        return DropdownMenuItem<String>(
                          value: targa,
                          child: Text(targa),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          targaSelezionata = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: latitudineController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Latitudine',
                        hintText: 'Es. 40.464',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: longitudineController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Longitudine',
                        hintText: 'Es. 17.247',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: raggioController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Raggio (metri)',
                        hintText: 'Es. 100',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('Annulla'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final latitudine = double.tryParse(
                      latitudineController.text.replaceAll(',', '.'),
                    );

                    final longitudine = double.tryParse(
                      longitudineController.text.replaceAll(',', '.'),
                    );

                    final raggio = double.tryParse(
                      raggioController.text.replaceAll(',', '.'),
                    );

                    if (targaSelezionata == null ||
                        latitudine == null ||
                        longitudine == null ||
                        raggio == null ||
                        raggio <= 0) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text('Inserisci valori validi.'),
                        ),
                      );
                      return;
                    }

                    try {
                      await _areaSicuraServizio.creaAreaSicura(
                        latitudine: latitudine,
                        longitudine: longitudine,
                        raggio: raggio,
                        targa: targaSelezionata!,
                      );

                      if (!dialogContext.mounted) return;
                      Navigator.of(dialogContext).pop(true);
                    } catch (e) {
                      if (!dialogContext.mounted) return;
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(
                          content: Text('Errore nella creazione: $e'),
                        ),
                      );
                    }
                  },
                  child: const Text('Salva'),
                ),
              ],
            );
          },
        );
      },
    );

    if (risultato == true && mounted) {
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Area sicura creata correttamente.'),
        ),
      );
    }
  }

  void _logout() async {
    _notificheTimer?.cancel();
    await _authServizio.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginSchermata()),
    );
  }

  List<Widget> _getPagine() {
    return [
      _buildSezioneVeicoli(),
      _buildSezionePosizioneEventi(),
      _buildSezioneAreeSicure(),
      _buildSezioneProfilo(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pagine = _getPagine();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sicurezza Veicoli'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                tooltip: 'Notifiche',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificheSchermata(),
                    ),
                  );
                  _caricaNumeroNotifiche();
                },
              ),
              if (_numeroNotificheNonLette > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        _numeroNotificheNonLette > 99
                            ? '99+'
                            : '$_numeroNotificheNonLette',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: pagine[_indiceSelezionato],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceSelezionato,
        onTap: (index) => setState(() => _indiceSelezionato = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Veicoli',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: 'Mappa & Eventi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shield),
            label: 'Aree Sicure',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profilo',
          ),
        ],
      ),
    );
  }

  Widget _buildSezioneVeicoli() {
    return FutureBuilder<List<dynamic>>(
      future: _veicoloServizio.getIMieiVeicoli(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Errore:\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        final veicoli = snapshot.data ?? [];

        return Column(
          children: [
            Expanded(
              child: veicoli.isEmpty
                  ? const Center(
                      child: Text('Nessun veicolo registrato.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: veicoli.length,
                      itemBuilder: (context, index) {
                        final v = veicoli[index];
                        final targa = v['targa'] ?? 'N/D';
                        final marca = v['marca'] ?? '';
                        final modello = v['modello'] ?? '';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const Icon(
                              Icons.directions_car,
                              size: 40,
                              color: Colors.blue,
                            ),
                            title: Text(
                              targa.toString().toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            subtitle: Text(
                              '$marca $modello'.trim().isEmpty
                                  ? 'Dettagli non disponibili'
                                  : 'Marca: $marca\nModello: $modello',
                              style: const TextStyle(height: 1.3),
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final risultato = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AggiungiVeicoloSchermata(),
                      ),
                    );

                    if (risultato == true && mounted) {
                      setState(() {});
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Aggiungi veicolo'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSezionePosizioneEventi() {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.orange),
                  title: const Text('Storico Eventi'),
                  subtitle: const Text('Apri registro'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EventiSchermata(),
                      ),
                    );
                  },
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: ListTile(
                  leading: const Icon(Icons.notifications_active, color: Colors.orange),
                  title: const Text('Notifiche'),
                  subtitle: const Text('Apri registro'),
                  onTap: _mostraModalNotifiche,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        const Expanded(
          child: MappaSchermata(),
        ),
      ],
    );
  }

  void _mostraModalNotifiche() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final List<dynamic> notifiche = await _notificaServizio.getNotifiche();

      if (!mounted) return;
      Navigator.pop(context);

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) {
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.6,
            minChildSize: 0.3,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const Text(
                      'Registro Notifiche',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: notifiche.isEmpty
                          ? const Center(
                              child: Text(
                                'Nessuna notifica presente.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollController,
                              itemCount: notifiche.length,
                              separatorBuilder: (context, index) => const Divider(),
                              itemBuilder: (context, index) {
                                final n = notifiche[index];
                                final messaggio = n['messaggio'] ?? n['titolo'] ?? 'Notifica di sistema';
                                final data = n['dataOra'] ?? n['data'] ?? '';
                                final tipo = (n['tipo'] ?? '').toString().toUpperCase();

                                IconData icona = Icons.notifications;
                                Color coloreIcona = Colors.blue;

                                if (tipo.contains('ALLARME') || tipo.contains('MOVIMENTO')) {
                                  icona = Icons.warning_amber_rounded;
                                  coloreIcona = Colors.red;
                                } else if (tipo.contains('BATTERIA')) {
                                  icona = Icons.battery_alert;
                                  coloreIcona = Colors.orange;
                                } else if (tipo.contains('GEOFENCE') || tipo.contains('AREA')) {
                                  icona = Icons.security;
                                  coloreIcona = Colors.purple;
                                }

                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: coloreIcona.withOpacity(0.1),
                                    child: Icon(icona, color: coloreIcona),
                                  ),
                                  title: Text(
                                    messaggio,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: data.isNotEmpty
                                      ? Text(
                                          data,
                                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        )
                                      : null,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore durante il recupero delle notifiche: $e')),
      );
    }
  }

  Widget _buildSezioneAreeSicure() {
    return FutureBuilder<List<dynamic>>(
      future: _areaSicuraServizio.getAreeSicure(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Errore nel recupero delle aree sicure.\n\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final aree = snapshot.data ?? [];

        final cerchiArea = aree.map((area) {
          final lat = double.tryParse(area['latitudine']?.toString() ?? '');
          final lng = double.tryParse(area['longitudine']?.toString() ?? '');
          final raggio = double.tryParse(area['raggio']?.toString() ?? '');

          if (lat == null || lng == null) return null;

          return CircleMarker(
            point: LatLng(lat, lng),
            radius: raggio ?? 100,
            useRadiusInMeter: true,
            color: Colors.blue.withOpacity(0.3),
            borderColor: Colors.blue,
            borderStrokeWidth: 2,
          );
        }).whereType<CircleMarker>().toList();

        final centroMappa = cerchiArea.isNotEmpty
            ? cerchiArea.first.point
            : const LatLng(41.9028, 12.4964);

        return Column(
          children: [
            Expanded(
              flex: 4,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: centroMappa,
                  initialZoom: cerchiArea.isNotEmpty ? 14.0 : 5.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.app_sicurezza_veicoli',
                  ),
                  CircleLayer(circles: cerchiArea),
                  MarkerLayer(
                    markers: cerchiArea.map((c) {
                      return Marker(
                        point: c.point,
                        width: 30,
                        height: 30,
                        child: const Icon(Icons.shield, color: Colors.indigo, size: 30),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Container(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Column(
                  children: [
                    Expanded(
                      child: aree.isEmpty
                          ? const Center(
                              child: Text('Nessuna area sicura configurata.'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: aree.length,
                              itemBuilder: (context, index) {
                                final area = aree[index];
                                final veicolo = area['veicolo'];
                                final id = area['idArea'];
                                final lat = area['latitudine'];
                                final lng = area['longitudine'];
                                final raggio = area['raggio'];
                                final targa = veicolo != null ? veicolo['targa'] : 'N/D';

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.security,
                                      color: Colors.indigo,
                                      size: 32,
                                    ),
                                    title: Text(
                                      'Area veicolo $targa',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Text(
                                      'Raggio: ${raggio ?? 'N/D'} m\nPos: $lat, $lng',
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () async {
                                        final conferma = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Elimina area sicura'),
                                            content: const Text('Vuoi eliminare questa area sicura?'),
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
                                          ),
                                        );

                                        if (conferma != true) return;

                                        try {
                                          await _areaSicuraServizio.eliminaAreaSicura(id);
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Area eliminata.')),
                                          );
                                          setState(() {});
                                        } catch (e) {
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Errore: $e')),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _mostraDialogNuovaArea,
                          icon: const Icon(Icons.add_location_alt),
                          label: const Text('Aggiungi Nuova Area Sicura'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSezioneProfilo() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(
          radius: 40,
          child: Icon(Icons.person, size: 50),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.bluetooth_connected, color: Colors.blue),
            title: const Text('Dispositivi BLE Autorizzati'),
            subtitle: const Text('Gestisci i dispositivi autorizzati'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DispositiviSchermata(),
                ),
              );
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.lock, color: Colors.grey),
            title: const Text('Sicurezza Account'),
            subtitle: const Text('Cambia password'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CambiaPasswordSchermata(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}