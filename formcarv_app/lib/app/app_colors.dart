import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF1F4F4);
  static const surfaceTint = Color(0xFFE2F1F1);
  static const card = surface;

  static const primary = Color(0xFF004953);
  static const accent = Color(0xFF008B8B);
  static const accentSoft = Color(0xFFE2F1F1);
  static const profileGradientAccent = Color(0xFFC7E6E6);
  static const profileGradientPrimary = Color(0xFFDBE6E7);
  static const profileGradientFade = Color(0xFFF1F7F7);
  static const profileMeshBlue = Color(0xFFDDECF2);
  static const profileMeshMint = Color(0xFFDFF1EC);
  static const action = primary;
  static const actionMuted = Color(0xFF003A42);

  static const textPrimary = Color(0xFF101415);
  static const textSecondary = Color(0xFF626A6A);
  static const textTertiary = Color(0xFF8A9292);
  static const iconPrimary = textPrimary;
  static const iconSecondary = textSecondary;
  static const iconDisabled = textTertiary;
  static const iconOnDark = surface;
  static const border = Color(0xFFE2E7E7);
  static const glass = surface;

  static const danger = Color(0xFFC73C36);
  static const energy = Color(0xFFB15F35);
  static const success = Color(0xFF397A68);
  static const sky = accentSoft;
}

class AppRadius {
  const AppRadius._();

  static const control = 12.0;
  static const card = 24.0;
  static const panel = 28.0;
  static const button = 999.0;
  static const input = 18.0;
  static const modal = 28.0;
  static const chip = 999.0;
}

class AppSpacing {
  const AppSpacing._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 20.0;
  static const section = 28.0;
  static const xl = 32.0;
}
