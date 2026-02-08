import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
/*Ce fichier AuthRepository est le cerveau logique de l'authentification. 
Il se place entre le AuthProvider (qui communique avec internet) 
et ton AuthController (qui gère l'affichage).
Son rôle est de transformer les réponses brutes du serveur (codes HTTP, texte)
en objets utilisables (UserModel) ou en erreurs compréhensibles.*/ 
class AuthRepository {
  final AuthProvider authProvider;
  AuthRepository({required this.authProvider});

  Future<UserModel?> login(String email, String password) async {
    final http.Response response;
    try {
      response = await authProvider.login(email, password);
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }

    if (response.body.isEmpty) {
      throw Exception('Réponse vide du serveur (status ${response.statusCode})');
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Réponse JSON invalide: ${response.body}');
      throw Exception('Réponse JSON invalide: ${response.body}');
    }

    if (response.statusCode == 200) {
      return UserModel.fromJson(body);
    } else {
      debugPrint('Login failed: ${response.request?.url} status=${response.statusCode} body=${response.body}');
      final message = body['message'] ?? body['error'] ?? body.toString();
      throw Exception(message);
    }
  }

  Future<UserModel?> register(String username, String email, String password) async {
    final http.Response response;
    try {
      response = await authProvider.register(username, email, password);
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }

    if (response.body.isEmpty) {
      throw Exception('Réponse vide du serveur (status ${response.statusCode})');
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Réponse JSON invalide: ${response.body}');
      throw Exception('Réponse JSON invalide: ${response.body}');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return UserModel.fromJson(body);
    } else {
      debugPrint('Register failed: ${response.request?.url} status=${response.statusCode} body=${response.body}');
      
      // Try to extract error message from Strapi response
      String message = 'Erreur lors de l\'inscription';
      
      // Check for nested error object (Strapi v4+ structure)
      if (body['error'] != null) {
        final error = body['error'];
        if (error is Map && error['message'] != null) {
          message = error['message'] ?? message;
        } else if (error is String) {
          message = error;
        }
      }
      
      // Check for direct message field
      if (body['message'] != null) {
        message = body['message'];
      }
      
      throw Exception(message);
    }
  }

  /// Fetch the current authenticated user from the server using the provided JWT.
  Future<UserModel?> fetchCurrentUser(String jwt) async {
    final uri = Uri.parse('${authProvider.baseUrl.replaceAll("/api", "")}/api/users/me');
    try {
      final resp = await http.get(uri, headers: {'Authorization': 'Bearer $jwt'}).timeout(Duration(seconds: 10));
      if (resp.statusCode == 200 && resp.body.isNotEmpty) {
        try {
          final Map<String, dynamic> body = jsonDecode(resp.body) as Map<String, dynamic>;
          // Build a UserModel with jwt and user map
          return UserModel.fromJson({'jwt': jwt, 'user': body});
        } catch (e) {
          debugPrint('Invalid JSON in /users/me: ${resp.body}');
          return null;
        }
      } else {
        debugPrint('Failed to fetch /users/me status=${resp.statusCode} body=${resp.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Network error fetching /users/me: $e');
      return null;
    }
  }
} 
/*AuthController appelle le Repository.
Le Repository demande au Provider de faire la requête HTTP.
Le Provider revient avec une réponse brute.
Le Repository vérifie le code (200, 400, 500), 
transforme le JSON en UserModel et le renvoie au Controller. */