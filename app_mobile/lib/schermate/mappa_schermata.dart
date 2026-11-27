import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../servizi/posizione_servizio.dart';
import '../servizi/veicolo_servizio.dart';

class MappaSchermata extends StatefulWidget {
  const MappaSchermata({super.key});

  @override
  State<MappaSchermata> createState() => _MappaSchermataState();
}

class _MappaSchermataState extends State<MappaSchermata> {
  final PosizioneServizio _posizioneServizio = PosizioneServizio();
  final VeicoloServizio _veicoloServizio = VeicoloServizio();
  final MapController _mapController = MapController();

  List<dynamic> _veicoli = [];
  String? _targaSelezionata;
  
  dynamic _ultimaPosizione;
  bool _caricamento = false;
  String? _errore;

  @override
  void initState() {
    super.initState();
    _caricaVeicoli();
  }

  Future<void> _caricaVeicoli() async {
    try {
      final veicoli = await _veicoloServizio.getIMieiVeicoli();
      if (!mounted) return;

      setState(() {
        _veicoli = veicoli;
        if (veicoli.isNotEmpty) {
          _targaSelezionata = veicoli.first['targa']?.toString();
        }
      });

      if (_targaSelezionata != null) {
        _caricaUltimaPosizione();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errore = 'Errore caricamento veicoli: $e';
      });
    }
  }

  Future<void> _caricaUltimaPosizione() async {
    if (_targaSelezionata == null) return;

    setState(() {
      _caricamento = true;
      _errore = null;
    });

    try {
      final pos = await _posizioneServizio.getUltimaPosizione(_targaSelezionata!);
      if (!mounted) return;

      setState(() {
        _ultimaPosizione = pos;
        _caricamento = false;
      });

      if (pos != null && pos['latitudine'] != null && pos['longitudine'] != null) {
        final lat = double.parse(pos['latitudine'].toString());
        final lng = double.parse(pos['longitudine'].toString());
        _mapController.move(LatLng(lat, lng), 15.0);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errore = e.toString().replaceFirst('Exception: ', '');
        _caricamento = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double? lat;
    double? lng;
    String dataOra = 'Non disponibile';

    if (_ultimaPosizione != null) {
      lat = double.tryParse(_ultimaPosizione['latitudine']?.toString() ?? '');
      lng = double.tryParse(_ultimaPosizione['longitudine']?.toString() ?? '');
      dataOra = _ultimaPosizione['dataOra']?.toString() ??
          _ultimaPosizione['timestamp']?.toString() ??
          'Data N/D';
    }

    final posValida = lat != null && lng != null;
    final puntoMappa = posValida ? LatLng(lat, lng) : const LatLng(41.9028, 12.4964); // Centro Italia default

    return Scaffold(
      body: Stack(
        children: [
          // Mappa interattiva OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: puntoMappa,
              initialZoom: posValida ? 15.0 : 5.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.app_sicurezza_veicoli',
              ),
              if (posValida)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: puntoMappa,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 45,
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Selettore Veicolo in alto
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _targaSelezionata,
                    hint: const Text('Seleziona un veicolo'),
                    items: _veicoli.map((v) {
                      final targa = v['targa']?.toString() ?? 'N/D';
                      return DropdownMenuItem<String>(
                        value: targa,
                        child: Text(
                          'Targa: $targa (${v['marca'] ?? ''} ${v['modello'] ?? ''})',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _targaSelezionata = val;
                      });
                      _caricaUltimaPosizione();
                    },
                  ),
                ),
              ),
            ),
          ),

          // Card info ultima posizione in basso
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_caricamento)
                      const CircularProgressIndicator()
                    else if (_errore != null)
                      Text(_errore!, style: const TextStyle(color: Colors.red))
                    else if (!posValida)
                      const Text(
                        'Nessuna posizione registrata per questo veicolo.',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      )
                    else ...[
                      Row(
                        children: [
                          const Icon(Icons.access_time, color: Colors.blue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ultimo aggiornamento:\n$dataOra',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Coordinate: ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _caricamento ? null : _caricaUltimaPosizione,
                        icon: const Icon(Icons.my_location),
                        label: const Text('Richiedi posizione corrente'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}