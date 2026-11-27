import 'dart:convert';
import 'package:http/http.dart' as http;

import '../configurazione/configurazione_api.dart';
import 'autenticazione_servizio.dart';

class NotificaServizio {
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

  // Tutte le notifiche dell'utente
  Future<List<dynamic>> getNotifiche() async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/notifiche',
    );

    final risposta = await http.get(
      url,
      headers: await _getHeaders(),
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body)
          as List<dynamic>;
    }

    throw Exception(
      'Errore notifiche: ${risposta.statusCode}',
    );
  }

  // Solo notifiche non lette
  Future<List<dynamic>> getNotificheNonLette() async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/notifiche/non-lette',
    );

    final risposta = await http.get(
      url,
      headers: await _getHeaders(),
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body)
          as List<dynamic>;
    }

    throw Exception(
      'Errore notifiche non lette: '
      '${risposta.statusCode}',
    );
  }

  // Segna come letta
  Future<dynamic> segnaComeLetta(int id) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/notifiche/$id/letta',
    );

    final risposta = await http.put(
      url,
      headers: await _getHeaders(),
    );

    if (risposta.statusCode == 200) {
      return jsonDecode(risposta.body);
    }

    throw Exception(
      'Errore nella modifica della notifica: '
      '${risposta.statusCode}',
    );
  }

  // Elimina notifica
  Future<void> eliminaNotifica(int id) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/notifiche/$id',
    );

    final risposta = await http.delete(
      url,
      headers: await _getHeaders(),
    );

    if (risposta.statusCode != 204) {
      throw Exception(
        'Errore nell\'eliminazione della notifica: '
        '${risposta.statusCode}',
      );
    }
  }
}