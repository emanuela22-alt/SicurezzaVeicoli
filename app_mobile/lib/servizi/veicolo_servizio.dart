import 'dart:convert';
import 'package:http/http.dart' as http;

import '../configurazione/configurazione_api.dart';
import 'autenticazione_servizio.dart';

class VeicoloServizio {
  final AutenticazioneServizio _authServizio = AutenticazioneServizio();

  /// Helper per aggiungere l'Header Authorization con il JWT
  Future<Map<String, String>> _getHeaders() async {
    final token = await _authServizio.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // OTTIENE I VEICOLI DELL'UTENTE
  Future<List<dynamic>> getIMieiVeicoli() async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/veicoli',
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
      'Errore nel recupero dei veicoli: ${risposta.statusCode}',
    );
  }

  // OTTIENE UN VEICOLO SPECIFICO
  Future<dynamic> getVeicolo(String targa) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/veicoli/${Uri.encodeComponent(targa)}',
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
      throw Exception('Veicolo non trovato');
    }

    throw Exception(
      'Errore nel recupero del veicolo: ${risposta.statusCode}',
    );
  }

  // AGGIUNGE UN VEICOLO
  Future<dynamic> aggiungiVeicolo({
    required String targa,
    required String marca,
    required String modello,
  }) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/veicoli',
    );

    final headers = await _getHeaders();

    final body = {
      'targa': targa,
      'marca': marca,
      'modello': modello,
    };

    final risposta = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );

    if (risposta.statusCode == 200 || risposta.statusCode == 201) {
      return jsonDecode(risposta.body);
    }

    if (risposta.statusCode == 400) {
      throw Exception(
        'Impossibile aggiungere il veicolo. La targa potrebbe essere già registrata.',
      );
    }

    throw Exception(
      'Errore durante l\'aggiunta del veicolo: ${risposta.statusCode}',
    );
  }

  // ELIMINA UN VEICOLO
  Future<void> eliminaVeicolo(String targa) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/veicoli/${Uri.encodeComponent(targa)}',
    );

    final headers = await _getHeaders();

    final risposta = await http.delete(
      url,
      headers: headers,
    );

    if (risposta.statusCode == 200 || risposta.statusCode == 204) {
      return;
    }

    if (risposta.statusCode == 404) {
      throw Exception(
        'Veicolo non trovato o non appartiene al tuo account.',
      );
    }

    throw Exception(
      'Errore durante l\'eliminazione del veicolo: ${risposta.statusCode}',
    );
  }

  // GESTIONE AREE SICURE 
  Future<void> creaAreaSicura(Map<String, dynamic> datiArea) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/aree-sicure',
    );

    final headers = await _getHeaders();

    final risposta = await http.post(
      url,
      headers: headers,
      body: jsonEncode(datiArea),
    );

    if (risposta.statusCode != 200 && risposta.statusCode != 201) {
      throw Exception(
        'Errore durante la creazione dell\'area: ${risposta.statusCode}',
      );
    }
  }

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
      'Errore nel recupero delle aree sicure: ${risposta.statusCode}',
    );
  }
}