import 'package:get/get.dart';

class ApiProvider extends GetConnect {
  // Remplacez par votre IP Strapi (assurez-vous que le port est 1337 par défaut)
  final String baseUrlStr = "http://193.111.250.244:1337/api";
//cd Documents/sunspace-backend npm run develop
  // Login avec Strapi
  Future<Response> login(String identifier, String password) {
    return post(
      '$baseUrlStr/auth/local',
      {
        "identifier": identifier, // Strapi utilise 'identifier' pour email ou username
        "password": password,
      },
    );
  }

  // Register avec Strapi
  Future<Response> register(String username, String email, String password) {
    return post(
      '$baseUrlStr/auth/local/register',
      {
        "username": username,
        "email": email,
        "password": password,
      },
    );
  }
}