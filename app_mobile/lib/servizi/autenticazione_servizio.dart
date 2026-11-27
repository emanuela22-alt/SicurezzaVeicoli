import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../configurazione/configurazione_api.dart';

class AutenticazioneServizio {
  Future<bool> login(String email, String password) async {
    final url = Uri.parse(ConfigurazioneApi.login);

    final risposta = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (risposta.statusCode >= 200 && risposta.statusCode < 300) {
      final dati = jsonDecode(risposta.body);

      final token = dati['token'];
      final emailUtente = dati['email'];
      final codiceFiscale = dati['codiceFiscale'];

      if (token != null) {
        final preferenze = await SharedPreferences.getInstance();
        await preferenze.setString('token', token.toString());
        
        if (emailUtente != null) {
          await preferenze.setString('email', emailUtente.toString());
        }
        if (codiceFiscale != null) {
          await preferenze.setString('codiceFiscale', codiceFiscale.toString());
        }

        return true;
      }
    }

    return false;
  }

  Future<String?> getToken() async {
    final preferenze = await SharedPreferences.getInstance();
    return preferenze.getString('token');
  }

  // Richiede l'invio del codice OTP via email
  Future<bool> richiediCodiceRecupero(String email) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/auth/richiedi-codice',
    );

    final risposta = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'email': email}),
    );

    return risposta.statusCode == 200;
  }

  // Richiesta di ripristino password senza accesso
  Future<bool> recuperaPassword({
    required String email,
    required String codice,
    required String nuovaPassword,
  }) async {
    final url = Uri.parse(
      '${ConfigurazioneApi.baseUrl}/api/auth/recupera-password',
    );

    final risposta = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'codice': codice,
        'nuovaPassword': nuovaPassword,
      }),
    );

    return risposta.statusCode == 200;
  }

  Future<void> logout() async {
    final preferenze = await SharedPreferences.getInstance();
    await preferenze.clear(); // Pulisce tutte le chiavi salvate (token, email, etc.)
  }
}