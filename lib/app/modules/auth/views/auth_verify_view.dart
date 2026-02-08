import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_5/app/data/local/secure_storage.dart';
import 'package:flutter_application_5/app/data/repositories/auth_repository.dart';
import 'package:flutter_application_5/app/data/providers/auth_provider.dart';
import 'package:flutter_application_5/app/modules/auth/controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';

class AuthVerifyView extends StatefulWidget {
  const AuthVerifyView({super.key});

  @override
  _AuthVerifyViewState createState() => _AuthVerifyViewState();
}

class _AuthVerifyViewState extends State<AuthVerifyView> {
  final String _message = 'Vérification de la session...';

  @override
  void initState() {
    super.initState();
    _verify();
  }

  Future<void> _verify() async {
    await Future.delayed(
      Duration(seconds: 5),
    ); // Artificial delay to show verification screen
    try {
      final token = await SecureStorage.getToken();
      if (token == null || token.isEmpty) {
        // No token -> go to login
        Get.offAllNamed(Routes.login);
        return;
      }

      // Get repository from bindings if available
      AuthRepository repo;
      if (Get.isRegistered<AuthRepository>()) {
        repo = Get.find<AuthRepository>();
      } else {
        final provider = Get.isRegistered<AuthProvider>()
            ? Get.find<AuthProvider>()
            : AuthProvider();
        repo = AuthRepository(authProvider: provider);
      }

      final user = await repo.fetchCurrentUser(token);
      if (user != null) {
        await SecureStorage.saveUser(user);
        // Update AuthController if present
        if (Get.isRegistered<AuthController>()) {
          try {
            final authCtrl = Get.find<AuthController>();
            authCtrl.currentUser.value = user.toJson();
          } catch (_) {}
        }
        Get.offAllNamed(Routes.dashboard);
      } else {
        await SecureStorage.clearAll();
        Get.offAllNamed(Routes.login);
      }
    } catch (e) {
      // On network error, clear storage and go to login
      await SecureStorage.clearAll();
      Get.offAllNamed(Routes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(_message),
          ],
        ),
      ),
    );
  }
}
/*Récupération du Badge (JWT) : Elle va voir dans le coffre-fort (SecureStorage) 
s'il y a un jeton. S'il n'y a rien, elle renvoie immédiatement vers le Login.

Vérification de Validité : Si elle trouve un jeton, 
elle ne fait pas aveuglément confiance.
 Elle appelle le serveur (fetchCurrentUser)
 pour lui demander : "Est-ce que ce jeton est toujours bon ?".
Décision Finale :

Succès : Le serveur valide, elle met à jour les infos de l'utilisateur et l'envoie sur le Dashboard.

Échec (ou erreur réseau) : Si le jeton est expiré ou si le serveur est injoignable, 
elle nettoie tout (clearAll) et renvoie vers le Login par sécurité. */