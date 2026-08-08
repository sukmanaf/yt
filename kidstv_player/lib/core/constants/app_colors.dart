import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary — Biru cerah (Doraemon style) ───────────────────────────────────
  static const Color primary = Color(0xFF00A8E8);
  static const Color primaryLight = Color(0xFF4FC3F7);
  static const Color primaryDark = Color(0xFF0288D1);

  // ── Secondary — Kuning cerah ────────────────────────────────────────────────
  static const Color secondary = Color(0xFFFFD600);
  static const Color secondaryLight = Color(0xFFFFEB3B);
  static const Color secondaryDark = Color(0xFFF9A825);

  // ── Accent — Merah muda (Upin Ipin) ────────────────────────────────────────
  static const Color accent = Color(0xFFE91E63);
  static const Color accentLight = Color(0xFFF06292);

  // ── Background ───────────────────────────────────────────────────────────────
  static const Color background = Color(0xFF0D1117); // Dark background untuk TV
  static const Color backgroundLight = Color(0xFF161B22);
  static const Color surface = Color(0xFF21262D);
  static const Color surfaceLight = Color(0xFF30363D);
  static const Color cardBackground = Color(0xFF1C2128);

  // ── Text ─────────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFE6EDF3);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textMuted = Color(0xFF484F58);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFF000000);

  // ── Focus / Selection — PENTING untuk TV ────────────────────────────────────
  static const Color focusBorder = Color(0xFFFFD600); // Kuning terang
  static const Color focusGlow = Color(0x55FFD600); // Glow semi-transparan
  static const Color focusBorderLight = Color(0xFF00A8E8); // Biru alternatif

  // ── Status ───────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF3FB950);
  static const Color warning = Color(0xFFD29922);
  static const Color error = Color(0xFFF85149);
  static const Color info = Color(0xFF58A6FF);

  // ── Watch Status ─────────────────────────────────────────────────────────────
  static const Color watched = Color(0xFF3FB950); // Hijau — selesai
  static const Color watchedBg = Color(0x223FB950);
  static const Color inProgress = Color(0xFFFF9800); // Oranye — lanjutkan
  static const Color inProgressBg = Color(0x22FF9800);
  static const Color unwatched = Color(0xFF58A6FF); // Biru — belum ditonton

  // ── Gradient ─────────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF0D1117), Color(0xFF0288D1), Color(0xFF00A8E8)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardOverlay = LinearGradient(
    colors: [Colors.transparent, Color(0xDD000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Overlay ───────────────────────────────────────────────────────────────────
  static const Color overlay = Color(0x88000000);
  static const Color shimmerBase = Color(0xFF21262D);
  static const Color shimmerHighlight = Color(0xFF30363D);
}
