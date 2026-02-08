// Module Login & Register

import 'package:get/get.dart';
import 'package:flutter_application_5/app/data/providers/auth_provider.dart';
import 'package:flutter_application_5/app/data/repositories/auth_repository.dart';
import 'package:flutter_application_5/app/modules/auth/controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthProvider>(() => AuthProvider());
    Get.lazyPut<AuthRepository>(() => AuthRepository(authProvider: Get.find()));
    Get.lazyPut<AuthController>(() => AuthController(repository: Get.find()));
  }
} 