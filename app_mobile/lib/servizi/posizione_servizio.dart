import 'dart:convert';
import 'package:http/http.dart' as http;

import '../configurazione/configurazione_api.dart';
import 'autenticazione_servizio.dart';

class PosizioneServizio {
  final AutenticazioneServizio _authServizio =
      AutenticazioneServizio();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authServizio.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Utente non autenticato');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Tutte le posizioni dei veicoli dell'utente
  Future<List<dynamic>> getMiePosizioni() async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/posizioni/mie',
    );

    final risposta = await http.get(
      url,
      headers: await _getHeaders(),
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body) as List<dynamic>;
    }

    throw Exception(
      'Errore nel recupero delle posizioni: ${risposta.statusCode}',
    );
  }

  // Ultima posizione di un determinato veicolo
    Future<dynamic> getUltimaPosizione([String? targa]) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/posizioni/veicolo/$targa/ultima',
    );


    final risposta = await http.get(
      url,
      headers: await _getHeaders(),
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body);
    }

    if (risposta.statusCode == 404) {
      return null;
    }

    throw Exception(
      'Errore nel recupero dell\'ultima posizione: '
      '${risposta.statusCode}',
    );
  }

  // Posizione specifica
  Future<dynamic> getPosizione(int id) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/posizioni/$id',
    );

    final risposta = await http.get(
      url,
      headers: await _getHeaders(),
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body);
    }

    if (risposta.statusCode == 404) {
      return null;
    }

    throw Exception(
      'Errore nel recupero della posizione: ${risposta.statusCode}',
    );
  }
}