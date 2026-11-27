import 'dart:convert';
import 'package:http/http.dart' as http;

import '../configurazione/configurazione_api.dart';
import 'autenticazione_servizio.dart';

class UtenteServizio {

  final AutenticazioneServizio _authServizio = AutenticazioneServizio();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authServizio.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null)
        'Authorization': 'Bearer $token',
    };
  }
Future<void> registraUtente({
    required String codiceFiscale,
    required String nome,
    required String cognome,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse(ConfigurazioneApi.registrazione);
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'codiceFiscale': codiceFiscale,
        'nome': nome,
        'cognome': cognome,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 200) {
      String messaggio = 'Errore durante la registrazione';

      try {
        final body = jsonDecode(response.body);

        if (body is Map && body.containsKey('errore')) {
          messaggio = body['errore'];
        } else if (body is String) {
          messaggio = body;
        }
      } catch (_) {}

      throw Exception(messaggio);
    }
  }
  
  Future<void> cambiaPassword({
    required String passwordAttuale,
    required String nuovaPassword,
  }) async {

    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/utenti/me/password',
    );

    final headers = await _getHeaders();

    final risposta = await http.put(
      url,
      headers: headers,
      body: jsonEncode({
        'passwordAttuale': passwordAttuale,
        'nuovaPassword': nuovaPassword,
      }),
    );

    if (risposta.statusCode != 200) {
      String messaggio = 'Errore durante il cambio password';

      try {
        final body = jsonDecode(risposta.body);

        if (body is String) {
          messaggio = body;
        }
      } catch (_) {}

      throw Exception(messaggio);
    }
  }
}