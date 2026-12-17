import 'package:flutter/material.dart';

/// App ke saare brand colors ek jagah. Ye app icon ke orange se liye gaye hain.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFEA580C); // orange
  static const Color primaryDark = Color(0xFFC2410C); // dark orange (cards)
  static const Color secondary = Color(0xFFDC2626); // icon gradient ka red
  static const Color primaryLight = Color(0xFFFFEDD5); // halka orange background
  static const Color primarySoft = Color(0xFFFDBA74); // chart ki halki bars

  // Splash screen ka gradient (app icon jaisa)
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
