import 'package:flutter/material.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Image.asset('assets/logo/logo_app.png', fit: BoxFit.contain),
        ),
        const SizedBox(height: 10),
        Text(
          'NONTONYUK',
          style: TextStyle(
            color: isDark ? Colors.white70 : const Color(0xFF777777),
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF111111),
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? Colors.white60 : const Color(0xFF777777),
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class AuthFormPanel extends StatelessWidget {
  const AuthFormPanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFFAFAFA),
        border: Border.all(
          color: isDark ? const Color(0xFF333333) : const Color(0xFFE7E7E7),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}

TextStyle authFieldLabelStyle(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return TextStyle(
    color: isDark ? Colors.white : const Color(0xFF111111),
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );
}

InputDecoration authInputDecoration(
  BuildContext context, {
  required String hintText,
  Widget? suffixIcon,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final borderColor = isDark
      ? const Color(0xFF393939)
      : const Color(0xFFE5E5E5);
  final borderRadius = BorderRadius.circular(2);

  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(
      color: isDark ? Colors.white54 : const Color(0xFF888888),
      fontSize: 14,
    ),
    filled: true,
    fillColor: isDark ? const Color(0xFF111111) : Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    suffixIcon: suffixIcon,
    suffixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 40),
    border: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: borderColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: isDark ? Colors.white : const Color(0xFF111111),
        width: 1.2,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: const BorderSide(color: Color(0xFFB3261E)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.2),
    ),
  );
}
