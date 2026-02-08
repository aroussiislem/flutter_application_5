import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/validators.dart';
import '../../../routes/app_routes.dart';
import 'package:flutter_application_5/app/data/repositories/auth_repository.dart';
import 'package:flutter_application_5/app/data/local/secure_storage.dart';

class AuthController extends GetxController {
  final AuthRepository repository;
  AuthController({required this.repository});

  var isLoading = false.obs;

  // Form controllers
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final currentUser = Rxn<Map<String, dynamic>>();
  bool _initialNavigationDone = false;
  String _cachedUsername =
      ''; // fallback to avoid reading controllers after dispose

  String get displayName {
    return currentUser.value?['user']?['username'] ?? _cachedUsername;
  }

  // Helper methods to avoid using controllers after dispose
  void _safeSetText(TextEditingController controller, String value) {
    try {
      controller.text = value;
    } catch (e, st) {
      debugPrint('SafeSetText error: $e');
      debugPrint(st.toString());
    }
  }

  void _safeClearController(TextEditingController controller) {
    try {
      controller.clear();
    } catch (e, st) {
      debugPrint('SafeClearController error: $e');
      debugPrint(st.toString());
    }
  }

  @override
  void onInit() {
    super.onInit();
    _loadSavedUser();
  }

  Future<void> _loadSavedUser() async {
    final user = await SecureStorage.getUser();
    final token = await SecureStorage.getToken();
    if (user != null) {
      _safeSetText(usernameController, user.username ?? '');
      _cachedUsername = user.username ?? user.email ?? '';
      _safeSetText(emailController, user.email ?? '');
      currentUser.value = user.toJson();
    }

    // If we have a saved token, verify it with the server before navigating.
    if (token != null && token.isNotEmpty && !_initialNavigationDone) {
      _initialNavigationDone = true;
      // verify after first frame to avoid navigation during binding init
      WidgetsBinding.instance.addPostFrameCallback((_) {
        () async {
          try {
            final fresh = await repository.fetchCurrentUser(token);
            if (fresh != null) {
              // valid token: persist fresh profile and navigate to dashboard
              await SecureStorage.saveUser(fresh);
              currentUser.value = fresh.toJson();
              _cachedUsername = fresh.username ?? _cachedUsername;
              if (Get.currentRoute != Routes.dashboard) {
                Get.offAllNamed(Routes.dashboard);
              }
            } else {
              // invalid token: clear storage and stay on login
              await SecureStorage.clearAll();
              if (Get.currentRoute != Routes.login) {
                Get.offAllNamed(Routes.login);
              }
            }
          } catch (e) {
            debugPrint('Token verification failed: $e');
            await SecureStorage.clearAll();
            if (Get.currentRoute != Routes.login) {
              Get.offAllNamed(Routes.login);
            }
          }
        }();
      });
    }
  }

  @override
  void onClose() {
    // Delay actual disposal to the next frame to avoid "used after being disposed"
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        usernameController.dispose();
        emailController.dispose();
        passwordController.dispose();
        confirmPasswordController.dispose();
      } catch (e) {
        debugPrint('Error disposing controllers: $e');
      }
    });
    super.onClose();
  }

  Future<void> login(String email, String password) async {
    email = email.trim();
    password = password.trim();

    if (!Validators.isValidEmail(email)) {
      Get.snackbar(
        'Erreur',
        'Email invalide',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (!Validators.isValidPassword(password)) {
      Get.snackbar(
        'Erreur',
        'Le mot de passe doit contenir au moins 6 caractères',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;
      final user = await repository.login(email, password);
      if (user != null) {
        // Persist token and user
        await SecureStorage.saveToken(user.jwt);
        await SecureStorage.saveUser(user);

        // Update UI/State with the verified user
        _safeSetText(usernameController, user.username ?? user.email ?? '');
        _cachedUsername = user.username ?? user.email ?? '';
        currentUser.value = user.toJson();

        // Try to fetch authoritative profile from server (users/me) and persist that instead
        try {
          final fresh = await repository.fetchCurrentUser(user.jwt ?? '');
          if (fresh != null) {
            await SecureStorage.saveUser(fresh);
            currentUser.value = fresh.toJson();
            _cachedUsername = fresh.username ?? _cachedUsername;
            debugPrint(
              'Fetched current user from server and updated local storage',
            );
          }
        } catch (e) {
          debugPrint('Error fetching current user after login/register: $e');
        }

        Get.snackbar(
          'Succès',
          'Bienvenue ${currentUser.value?['user']?['username'] ?? user.email}',
        );
        Get.offAllNamed(Routes.dashboard);
      }
    } catch (e) {
      Get.snackbar('Erreur', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(
    String username,
    String email,
    String password,
    String confirm,
  ) async {
    username = username.trim();
    email = email.trim();
    password = password.trim();
    confirm = confirm.trim();

    if (username.isEmpty) {
      Get.snackbar(
        'Erreur',
        'Nom d\'utilisateur requis',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (!Validators.isValidEmail(email)) {
      Get.snackbar(
        'Erreur',
        'Email invalide',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (password.length < 8) {
      Get.snackbar(
        'Erreur',
        'Le mot de passe doit contenir au moins 8 caractères',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (password != confirm) {
      Get.snackbar(
        'Erreur',
        'Les mots de passe ne correspondent pas',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;
      final user = await repository.register(username, email, password);
      if (user != null) {
        await SecureStorage.saveToken(user.jwt);
        await SecureStorage.saveUser(user);

        // Update UI/State
        _safeSetText(usernameController, user.username ?? user.email ?? '');
        _cachedUsername = user.username ?? user.email ?? '';
        currentUser.value = user.toJson();

        try {
          final fresh = await repository.fetchCurrentUser(user.jwt ?? '');
          if (fresh != null) {
            await SecureStorage.saveUser(fresh);
            currentUser.value = fresh.toJson();
            _cachedUsername = fresh.username ?? _cachedUsername;
            debugPrint(
              'Fetched current user from server after register and updated local storage',
            );
          }
        } catch (e) {
          debugPrint('Error fetching current user after register: $e');
        }

        Get.snackbar('Succès', 'Compte créé');
        Get.offAllNamed(Routes.dashboard);
      }
    } catch (e) {
      Get.snackbar('Erreur', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      debugPrint('Attempting logout and clearing secure storage');
      await SecureStorage.clearAll();
      debugPrint('Secure storage cleared');

      _safeClearController(usernameController);
      _safeClearController(emailController);
      _safeClearController(passwordController);
      currentUser.value = null;
      _cachedUsername = '';

      Get.snackbar(
        'Succès',
        'Déconnexion effectuée',
        snackPosition: SnackPosition.BOTTOM,
      );
      // slight delay to let snackbar show before navigating
      await Future.delayed(Duration(milliseconds: 150));
      Get.offAllNamed(Routes.login);
    } catch (e, st) {
      debugPrint('Logout error: $e');
      debugPrint(st.toString());
      Get.snackbar(
        'Erreur',
        'Impossible de se déconnecter',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
} 
/*Schéma simplifié du fonctionnement
L'utilisateur clique sur "Login".

L'AuthController vérifie si les champs sont remplis.

L'AuthController demande au Repository d'appeler l'API.

Si succès, L'AuthController enregistre le badge dans le SecureStorage et change de page. */