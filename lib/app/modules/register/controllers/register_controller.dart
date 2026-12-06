import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_routes.dart';

class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirm = true.obs;

  @override
  void onClose() {
    // Let the outgoing route finish its transition before disposing field controllers.
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      nameController.dispose();
      emailController.dispose();
      passwordController.dispose();
      confirmPasswordController.dispose();
    });
    super.onClose();
  }

  Future<void> submitRegister() async {
    if (isLoading.value) return;
    final form = formKey.currentState;
    if (form == null || !form.validate()) return;
    isLoading.value = true;
    final success = await AuthService.to.register(
      nameController.text.trim(),
      emailController.text.trim(),
      passwordController.text,
    );
    isLoading.value = false;

    if (!success) return;

    final isDark = Get.theme.brightness == Brightness.dark;
    Get.offAllNamed(Routes.LOGIN, arguments: Get.arguments);
    Get.snackbar(
      'Akun berhasil dibuat',
      'Email Anda sudah terdaftar dengan aman. Silakan masuk.',
      titleText: const Text(
        'Akun berhasil dibuat',
        style: TextStyle(
          color: Color(0xFF171717),
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      messageText: const Text(
        'Email Anda sudah terdaftar dengan aman. Silakan masuk.',
        style: TextStyle(color: Color(0xFF666666), fontSize: 12, height: 1.35),
      ),
      icon: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: Color(0xFF171717),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 22),
      ),
      shouldIconPulse: false,
      snackPosition: SnackPosition.BOTTOM,
      snackStyle: SnackStyle.FLOATING,
      backgroundColor: isDark ? const Color(0xFFF7F7F7) : Colors.white,
      colorText: const Color(0xFF171717),
      borderColor: const Color(0xFFE7E7E7),
      borderWidth: 1,
      borderRadius: 14,
      margin: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      duration: const Duration(milliseconds: 1900),
      animationDuration: const Duration(milliseconds: 260),
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
