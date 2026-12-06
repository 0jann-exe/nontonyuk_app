import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showGuestLoginSnackbar() {
  Get.closeAllSnackbars();
  Get.snackbar(
    '',
    '',
    titleText: const Text(
      'Silahkan login terlebih dahulu',
      style: TextStyle(
        color: Color(0xFF171717),
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
    messageText: const Padding(
      padding: EdgeInsets.only(top: 3),
      child: Text(
        'Masuk untuk menyimpan serial favorit dan catatanmu.',
        style: TextStyle(color: Color(0xFF707070), fontSize: 11, height: 1.35),
      ),
    ),
    icon: Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: Color(0xFF171717),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.bookmark_add_outlined,
        color: Colors.white,
        size: 19,
      ),
    ),
    shouldIconPulse: false,
    snackPosition: SnackPosition.TOP,
    snackStyle: SnackStyle.FLOATING,
    backgroundColor: Colors.white,
    colorText: const Color(0xFF171717),
    borderColor: const Color(0xFFE7E7E7),
    borderWidth: 1,
    borderRadius: 12,
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    duration: const Duration(seconds: 3),
    animationDuration: const Duration(milliseconds: 260),
    forwardAnimationCurve: Curves.easeOutCubic,
    reverseAnimationCurve: Curves.easeInCubic,
    boxShadows: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.12),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ],
  );
}
