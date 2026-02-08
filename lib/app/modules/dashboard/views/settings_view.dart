import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/sun_card.dart';
import '../../../widgets/sun_primary_button.dart';
import '../../../widgets/sun_input_field.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is initialized
    Get.put(SettingsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text("Paramètres", style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            "Gérez vos préférences et votre sécurité",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),

          // Security Card
          SunCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Sécurité",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            "Modifier votre mot de passe",
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SizedBox(height: 24),
                Obx(() {
                  if (!controller.isChangingPassword.value) {
                    return SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: controller.togglePasswordChange,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: const Color(
                            0xFFF0F7FF,
                          ), // Light blue bg
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text("Changer le mot de passe"),
                      ),
                    );
                  } else {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SunInputField(
                          label: "Mot de passe actuel",
                          hint: "Entrez votre mot de passe actuel",
                          controller: controller.currentPasswordController,
                        ),
                        SunInputField(
                          label: "Nouveau mot de passe",
                          hint: "Entrez votre nouveau mot de passe",
                          isPassword: true,
                          controller: controller.newPasswordController,
                        ),
                        SunInputField(
                          label: "Confirmer le mot de passe",
                          hint: "Confirmez votre nouveau mot de passe",
                          isPassword: true,
                          controller: controller.confirmPasswordController,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: SunPrimaryButton(
                                text: "Enregistrer",
                                onPressed: controller.savePassword,
                                isLoading: controller.isLoadingPassword.value,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: controller.cancelPasswordChange,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  backgroundColor: Colors.grey[100],
                                  side: BorderSide(color: Colors.grey[300]!),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  foregroundColor: Colors.black87,
                                ),
                                child: const Text("Annuler"),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                }),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Notifications Card
          SunCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notifications_none,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Notifications",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            "Contrôlez comment vous recevez les notifications",
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                _buildNotifRow(
                  "Notifications par email",
                  "Recevez les mises à jour importantes par email",
                  controller.emailNotif,
                ),
                _buildNotifRow(
                  "Notifications par SMS",
                  "Recevez les alertes critiques par SMS",
                  controller.smsNotif,
                ),
                _buildNotifRow(
                  "Notifications push",
                  "Recevez les notifications en temps réel",
                  controller.pushNotif,
                ),

                const SizedBox(height: 24),
                Obx(
                  () => SunPrimaryButton(
                    text: "Enregistrer les préférences",
                    onPressed: controller.savePreferences,
                    isLoading: controller.isLoadingPrefs.value,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Quit Card
          SunCard(
            padding: const EdgeInsets.all(24),
            color: AppColors.errorBackground,
            border: BorderSide(color: AppColors.errorBorder),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Quitter", style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  "Déconnectez-vous de votre compte",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Get.find<AuthController>().logout(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.white.withOpacity(0.5),
                      side: const BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      foregroundColor: AppColors.error,
                    ),
                    child: const Text("Se déconnecter"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotifRow(String title, String subtitle, RxBool value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: value.value,
                onChanged: (val) => value.value = val ?? false,
                activeColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
