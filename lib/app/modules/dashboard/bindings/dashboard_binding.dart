// Module Dashboard

import 'package:get/get.dart';
import 'package:flutter_application_5/app/modules/dashboard/controllers/dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
  }
}
/*Organisation	Sépare la logique de création de l'interface visuelle.
Performance	Ne charge le contrôleur que si nécessaire (lazyPut).
Lien	Connecte le DashboardController à la route /dashboard */