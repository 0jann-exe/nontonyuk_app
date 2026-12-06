import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  final isLoading = false.obs;
  final obscurePassword = true.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> submitLogin(String email, String password) async {
    if (isLoading.value) return;

    isLoading.value = true;
    try {
      final success = await AuthService.to.login(email.trim(), password);
      if (isClosed || !success) return;

      Get.snackbar(
        'Selamat Datang',
        'Berhasil masuk ke NontonYuk.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      final navigation = Get.arguments;
      if (navigation is Map && navigation['redirect'] is String) {
        Get.offNamed(navigation['redirect'] as String, arguments: navigation);
      } else if (navigation is String && navigation.isNotEmpty) {
        Get.offNamed(navigation);
      } else {
        Get.offAllNamed(Routes.HOME);
      }
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }
}
