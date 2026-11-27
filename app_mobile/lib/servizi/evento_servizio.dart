import 'dart:convert';
import 'package:http/http.dart' as http;

import '../configurazione/configurazione_api.dart';
import 'autenticazione_servizio.dart';

class EventoServizio {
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

  // TUTTI GLI EVENTI DEI VEICOLI DELL'UTENTE
  Future<List<dynamic>> getEventi() async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/eventi',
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
      'Errore nel recupero degli eventi: '
      '${risposta.statusCode}',
    );
  }

  // EVENTI DI UNO SPECIFICO VEICOLO
  Future<List<dynamic>> getEventiVeicolo(
      String targa) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/eventi/veicolo/$targa',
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
      'Errore nel recupero degli eventi del veicolo: '
      '${risposta.statusCode}',
    );
  }

  // EVENTO SINGOLO
  Future<dynamic> getEvento(int id) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/eventi/$id',
    );

    final headers = await _getHeaders();

    final risposta = await http.get(
      url,
      headers: headers,
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body);
    }

    throw Exception(
      'Evento non trovato: ${risposta.statusCode}',
    );
  }
}
