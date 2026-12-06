import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/widgets/auth_components.dart';
import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: controller.formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthBrandHeader(
                      title: 'Buat akun baru',
                      subtitle:
                          'Simpan serial favorit dan catatan pribadi Anda.',
                    ),
                    const SizedBox(height: 26),
                    AuthFormPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Nama Lengkap',
                            style: authFieldLabelStyle(context),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: controller.nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: authInputDecoration(
                              context,
                              hintText: 'Masukkan nama lengkap',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama lengkap wajib diisi';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 13),
                          Text('Email', style: authFieldLabelStyle(context)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: controller.emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: authInputDecoration(
                              context,
                              hintText: 'nama@domain.com',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email wajib diisi';
                              }
                              if (!GetUtils.isEmail(value.trim())) {
                                return 'Format email tidak valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 13),
                          Text(
                            'Kata Sandi',
                            style: authFieldLabelStyle(context),
                          ),
                          const SizedBox(height: 6),
                          Obx(
                            () => TextFormField(
                              controller: controller.passwordController,
                              obscureText: controller.obscurePassword.value,
                              textInputAction: TextInputAction.next,
                              decoration: authInputDecoration(
                                context,
                                hintText: 'Minimal 6 karakter',
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    controller.obscurePassword.value
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 18,
                                  ),
                                  onPressed: controller.obscurePassword.toggle,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Kata sandi wajib diisi';
                                }
                                if (value.length < 6) {
                                  return 'Kata sandi minimal 6 karakter';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            'Konfirmasi Kata Sandi',
                            style: authFieldLabelStyle(context),
                          ),
                          const SizedBox(height: 6),
                          Obx(
                            () => TextFormField(
                              controller: controller.confirmPasswordController,
                              obscureText: controller.obscureConfirm.value,
                              textInputAction: TextInputAction.done,
                              decoration: authInputDecoration(
                                context,
                                hintText: 'Ulangi kata sandi',
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    controller.obscureConfirm.value
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 18,
                                  ),
                                  onPressed: controller.obscureConfirm.toggle,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Konfirmasi kata sandi wajib diisi';
                                }
                                if (value !=
                                    controller.passwordController.text) {
                                  return 'Kata sandi tidak cocok';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 18),
                          Obx(
                            () => SizedBox(
                              height: 42,
                              child: ElevatedButton(
                                onPressed: controller.isLoading.value
                                    ? null
                                    : controller.submitRegister,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark
                                      ? Colors.white
                                      : Colors.black,
                                  foregroundColor: isDark
                                      ? Colors.black
                                      : Colors.white,
                                  disabledBackgroundColor: isDark
                                      ? Colors.white70
                                      : Colors.black54,
                                  elevation: 0,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.zero,
                                  ),
                                ),
                                child: controller.isLoading.value
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: isDark
                                              ? Colors.black
                                              : Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Buat Akun',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Sudah punya akun? ',
                          style: TextStyle(
                            color: isDark
                                ? Colors.white60
                                : const Color(0xFF777777),
                            fontSize: 13,
                          ),
                        ),
                        GestureDetector(
                          onTap: Get.back,
                          child: Text(
                            'Masuk',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
