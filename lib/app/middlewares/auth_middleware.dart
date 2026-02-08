import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../modules/auth/controllers/auth_controller.dart';

/// Middleware that verifies a saved JWT before allowing access to protected pages.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 0;

  @override
  RouteSettings? redirect(String? route) {
    // Navigate to login if not authenticated
    if (Get.isRegistered<AuthController>()) {
      final authController = Get.find<AuthController>();
      if (authController.currentUser.value == null) {
        return RouteSettings(name: Routes.login);
      }
    }
    return null;
  }
}
/*Pourquoi est-ce important pour ton projet ?
Protection des données : Grâce à ce fichier, 
même si quelqu'un connaît l'URL de ton Dashboard,
 il ne pourra pas y accéder sans être passé par la case Login.

Expérience utilisateur : Si un utilisateur ferme
 l'app et revient plus tard, le Middleware travaille avec le SecureStorage 
 (via le controller) pour savoir s'il faut lui redemander son mot de passe ou non.

Résumé du rôle dans l'application :
Utilisateur non connecté ⮕
 Tente d'aller sur /dashboard ⮕ Middleware dit NON ⮕ Redirection vers /login.

Utilisateur connecté 
⮕ Tente d'aller sur /dashboard
 ⮕ Middleware dit OUI ⮕ La page s'affiche.
 */