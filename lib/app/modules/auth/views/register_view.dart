import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../widgets/sun_input_field.dart';
import '../../../widgets/sun_card.dart';
import '../../../widgets/sun_primary_button.dart';
import '../../../routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 400),
            child: SunCard(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo: Blue Gradient Square with 'S'
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryGradientStart,
                          AppColors.primaryGradientEnd,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'S',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Title
                  Text(
                    "SUNSPACE",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Créer votre compte",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: 24),

                  // Inputs
                  SunInputField(
                    label: "Nom d'utilisateur",
                    hint: "Jean Dupont",
                    icon: Icons.person_outline,
                    controller: controller.usernameController,
                  ),
                  SunInputField(
                    label: "Adresse email",
                    hint: "vous@exemple.com",
                    icon: Icons.email_outlined,
                    controller: controller.emailController,
                  ),
                  SunInputField(
                    label: "Mot de passe",
                    hint: "••••••••",
                    icon: Icons.lock_outline,
                    isPassword: true,
                    controller: controller.passwordController,
                  ),
                  // Minimum characters text
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 0, bottom: 16),
                      child: Text(
                        "Minimum 8 caractères",
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
                  SunInputField(
                    label: "Confirmer le mot de passe",
                    hint: "••••••••",
                    icon: Icons.lock_outline,
                    isPassword: true,
                    controller: controller.confirmPasswordController,
                  ),

                  // Terms Checkbox
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: false, // TODO: bind to controller variable
                          onChanged: (val) {},
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                            children: [
                              TextSpan(text: "J'accepte les "),
                              TextSpan(
                                text: "conditions d'utilisation",
                                style: TextStyle(color: AppColors.link),
                              ),
                              TextSpan(text: " et la "),
                              TextSpan(
                                text: "politique de confidentialité",
                                style: TextStyle(color: AppColors.link),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  Obx(
                    () => SunPrimaryButton(
                      text: "S'inscrire",
                      isLoading: controller.isLoading.value,
                      onPressed: () => controller.register(
                        controller.usernameController.text,
                        controller.emailController.text,
                        controller.passwordController.text,
                        controller.confirmPasswordController.text,
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  // Divider "Ou"
                  Row(
                    children: [
                      Expanded(child: Divider(color: AppColors.divider)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text("Ou", style: TextStyle(color: Colors.grey)),
                      ),
                      Expanded(child: Divider(color: AppColors.divider)),
                    ],
                  ),

                  SizedBox(height: 24),

                  // Footer Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Déjà inscrit? ",
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed(Routes.login),
                        child: Text(
                          "Se connecter",
                          style: TextStyle(
                            color: AppColors.link,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  // Benefits Box
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.benefitsBackground, // Low opacity blue
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.benefitsBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBenefitItem("Réservez vos espaces"),
                        SizedBox(height: 8),
                        _buildBenefitItem("Suivez vos cours"),
                        SizedBox(height: 8),
                        _buildBenefitItem("Collaborez avec d'autres"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitItem(String text) {
    return Row(
      children: [
        Icon(Icons.check_circle_outline, color: AppColors.primary, size: 20),
        SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: AppColors.benefitsText,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
