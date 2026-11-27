import 'dart:convert';
import 'package:http/http.dart' as http;

import '../configurazione/configurazione_api.dart';
import 'autenticazione_servizio.dart';

class DispositivoServizio {
  final AutenticazioneServizio _authServizio =
      AutenticazioneServizio();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authServizio.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null)
        'Authorization': 'Bearer $token',
    };
  }

  //PER OTTENERE TUTTI I DISPOSITIVI DEI VEICOLI DELL'UTENTE
  Future<List<dynamic>> getDispositivi() async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/dispositivi',
    );

    final headers = await _getHeaders();

    final risposta = await http.get(
      url,
      headers: headers,
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body) as List<dynamic>;
    }

    throw Exception(
      'Errore nel recupero dei dispositivi: '
      '${risposta.statusCode}',
    );
  }

  // PER OTTENERE UN DISPOSITIVO SPECIFICO
  Future<dynamic> getDispositivo(String macAddress) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/dispositivi/'
      '${Uri.encodeComponent(macAddress)}',
    );

    final headers = await _getHeaders();

    final risposta = await http.get(
      url,
      headers: headers,
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body);
    }

    if (risposta.statusCode == 404) {
      throw Exception('Dispositivo non trovato');
    }

    throw Exception(
      'Errore nel recupero del dispositivo: '
      '${risposta.statusCode}',
    );
  }

  // PER OTTENERE I DISPOSITIVI DI UN VEICOLO
  Future<List<dynamic>> getDispositiviPerVeicolo(
      String targa) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/dispositivi/veicolo/'
      '${Uri.encodeComponent(targa)}',
    );

    final headers = await _getHeaders();

    final risposta = await http.get(
      url,
      headers: headers,
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body) as List<dynamic>;
    }

    throw Exception(
      'Errore nel recupero dei dispositivi del veicolo: '
      '${risposta.statusCode}',
    );
  }

  // AGGIUNGE UN DISPOSITIVO
Future<void> aggiungiDispositivo({
  required String macAddress,
  required String nomeDispositivo,
  required String targa,
  bool permesso = true,
}) async {
  final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/dispositivi',
    );
  final headers = await _getHeaders();

  final body = {
    'macAddress': macAddress,
    'nomeDispositivo': nomeDispositivo,
    'permesso': permesso,
    'veicolo': {
    'targa': targa,
    },
  };

    final risposta = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );

    if (risposta.statusCode == 200 ||
        risposta.statusCode == 201) {
      return jsonDecode(risposta.body);
    }

    if (risposta.statusCode == 400) {
      throw Exception(
        'Impossibile associare il dispositivo. '
        'Controlla il MAC address e il veicolo.',
      );
    }

    throw Exception(
      'Errore durante l\'aggiunta del dispositivo: '
      '${risposta.statusCode}',
    );
  }

  // ELIMINA UN DISPOSITIVO
  Future<void> eliminaDispositivo(
      String macAddress) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/dispositivi/'
      '${Uri.encodeComponent(macAddress)}',
    );

    final headers = await _getHeaders();

    final risposta = await http.delete(
      url,
      headers: headers,
    );

    if (risposta.statusCode == 204) {
      return;
    }

    if (risposta.statusCode == 404) {
      throw Exception(
        'Dispositivo non trovato o non appartiene ai tuoi veicoli.',
      );
    }

    throw Exception(
      'Errore durante l\'eliminazione del dispositivo: '
      '${risposta.statusCode}',
    );
  }
}