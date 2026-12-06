import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Rxn<User> currentUser = Rxn<User>();

  bool get isLoggedIn => currentUser.value != null;
  String get userEmail => currentUser.value?.email ?? '';
  String get uid => currentUser.value?.uid ?? '';

  @override
  void onInit() {
    super.onInit();
    currentUser.bindStream(_auth.authStateChanges());
  }

  Future<void> waitForInitialState() async {
    currentUser.value = await _auth.authStateChanges().first;
  }

  Future<bool> login(String email, String password) async {
    try {
      final credential = await _auth
          .signInWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(const Duration(seconds: 10));
      currentUser.value = credential.user;
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Gagal Masuk',
        _mapFirebaseError(e.code),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return false;
    } on TimeoutException {
      Get.snackbar(
        'Gagal Masuk',
        'Login melewati batas waktu 10 detik. Periksa koneksi internet dan pengaturan Firebase Authentication.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return false;
    } catch (_) {
      Get.snackbar(
        'Gagal Masuk',
        'Terjadi kesalahan tak terduga. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
      await _auth.signOut();
      currentUser.value = null;
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Gagal Mendaftar',
        _mapFirebaseError(e.code),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return false;
    } catch (_) {
      Get.snackbar(
        'Gagal Mendaftar',
        'Terjadi kesalahan tak terduga. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    Get.snackbar(
      'Berhasil Keluar',
      'Sesi Anda telah berakhir.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
    Get.offAllNamed(Routes.LOGIN);
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'wrong-password':
        return 'Kata sandi yang Anda masukkan salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
      default:
        return 'Autentikasi gagal ($code). Silakan coba lagi.';
    }
  }
}
