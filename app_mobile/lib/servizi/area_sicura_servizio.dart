import 'dart:convert';
import 'package:http/http.dart' as http;

import '../configurazione/configurazione_api.dart';
import 'autenticazione_servizio.dart';

class AreaSicuraServizio {
  final AutenticazioneServizio _authServizio =
      AutenticazioneServizio();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authServizio.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  //AREE SICURE DELL'UTENTE
  // GET /api/aree-sicure
  Future<List<dynamic>> getAreeSicure() async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/aree-sicure',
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
      'Errore nel recupero delle aree sicure: '
      '${risposta.statusCode}',
    );
  }

  //AREE SICURE DI UN VEICOLO
  Future<List<dynamic>> getAreeSicureVeicolo(
      String targa) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/aree-sicure/veicolo/$targa',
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
      'Errore nel recupero delle aree del veicolo: '
      '${risposta.statusCode}',
    );
  }

  // CREA UNA NUOVA AREA SICURA
  Future<dynamic> creaAreaSicura({
    required double latitudine,
    required double longitudine,
    required double raggio,
    required String targa,
  }) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/aree-sicure',
    );

    final headers = await _getHeaders();

    final body = jsonEncode({
      'latitudine': latitudine,
      'longitudine': longitudine,
      'raggio': raggio,
      'veicolo': {
        'targa': targa,
      },
    });

    final risposta = await http.post(
      url,
      headers: headers,
      body: body,
    );

    if (risposta.statusCode == 201) {
      return jsonDecode(risposta.body);
    }

    throw Exception(
      'Errore nella creazione dell\'area sicura: '
      '${risposta.statusCode}\n'
      '${risposta.body}',
    );
  }

  // ELIMINA AREA SICURA
  Future<void> eliminaAreaSicura(int id) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/aree-sicure/$id',
    );

    final headers = await _getHeaders();

    final risposta = await http.delete(
      url,
      headers: headers,
    );

    if (risposta.statusCode != 204) {
      throw Exception(
        'Errore nell\'eliminazione dell\'area: '
        '${risposta.statusCode}',
      );
    }
  }
}