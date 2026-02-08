import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsController extends GetxController {
  // Security
  final RxBool isLoadingPassword = false.obs;

  // Notifications
  final RxBool emailNotif = true.obs;
  final RxBool smsNotif = false.obs;
  final RxBool pushNotif = true.obs;
  final RxBool isLoadingPrefs = false.obs;

  // Password Change State
  final RxBool isChangingPassword = false.obs;
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  void togglePasswordChange() {
    isChangingPassword.value = !isChangingPassword.value;
    if (!isChangingPassword.value) {
      _clearPasswordFields();
    }
  }

  void savePassword() async {
    isLoadingPassword.value = true;
    await Future.delayed(Duration(seconds: 1)); // Mock API call
    isLoadingPassword.value = false;

    Get.snackbar(
      "Succès",
      "Mot de passe mis à jour avec succès",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: EdgeInsets.all(16),
    );
    togglePasswordChange();
  }

  void cancelPasswordChange() {
    togglePasswordChange();
  }

  void _clearPasswordFields() {
    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void savePreferences() async {
    isLoadingPrefs.value = true;
    await Future.delayed(Duration(seconds: 1));
    isLoadingPrefs.value = false;
    Get.snackbar(
      "Succès",
      "Préférences enregistrées",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: EdgeInsets.all(16),
    );
  }
}
