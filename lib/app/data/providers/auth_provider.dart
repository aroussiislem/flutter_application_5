// Appels API (POST /login, /register)
//t le moteur de communication réseau
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/utils/constants.dart';

class AuthProvider {
  // Use the configured API base URL from Constants
  final String baseUrl = Constants.apiUrl;

  Future<http.Response> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl/auth/local');
    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'identifier': email, 'password': password}),
          )
          .timeout(Duration(seconds: 10));
      return response;
    } catch (e) {
      rethrow; // Let the caller handle the exception (timeout/socket/etc.)
    }
  }

  Future<http.Response> register(String username, String email, String password) async {
    final uri = Uri.parse('$baseUrl/auth/local/register');
    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'email': email, 'password': password}),
          )
          .timeout(Duration(seconds: 10));
      return response;
    } catch (e) {
      rethrow;
    }
  }
} 
/*Son rôle dans ton application
Il sert de couche de service. Son seul travail est de faire le "sale boulot" technique :
Ouvrir une connexion internet.
Préparer les données en JSON.
Attendre la réponse.
Renvoyer le résultat brut (Succès ou Erreur) au reste de l'application.
Pourquoi est-ce important ?
C'est ici que tu peux voir si tes problèmes de connexion viennent du réseau. 
Si tu reçois une erreur avant les 10 secondes, c'est le serveur qui a répondu 
(probablement ton Erreur 500). Si tu attends 10 secondes et que ça s'arrête,
 c'est que ton application n'arrive même pas à atteindre l'adresse IP.*/