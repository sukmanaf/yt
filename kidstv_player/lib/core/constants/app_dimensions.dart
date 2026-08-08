class AppDimensions {
  AppDimensions._();

  // ── Category Card ─────────────────────────────────────────────────────────────
  static const double categoryCardWidth = 260.0;
  static const double categoryCardHeight = 340.0;
  static const double categoryCardAspectRatio = 260 / 340; // ~0.76

  // ── Video Card ────────────────────────────────────────────────────────────────
  static const double videoCardWidth = 480.0;
  static const double videoCardHeight = 300.0;
  static const double videoCardAspectRatio = 16 / 9;
  static const double videoCardInfoHeight = 80.0;

  // ── Grid ──────────────────────────────────────────────────────────────────────
  static const int homeGridColumns = 4; // 4 kolom di Home (landscape TV)
  static const int categoryGridColumns = 2; // 2 kolom di Category Detail
  static const double gridSpacing = 20.0;
  static const double gridPadding = 40.0;

  // ── Spacing ───────────────────────────────────────────────────────────────────
  static const double spacingXXS = 4.0;
  static const double spacingXS = 8.0;
  static const double spacingSM = 12.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  static const double spacingXXXL = 64.0;

  // ── Border Radius ─────────────────────────────────────────────────────────────
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;
  static const double radiusFull = 999.0;

  // ── Focus / TV ───────────────────────────────────────────────────────────────
  static const double focusBorderWidth = 4.0;
  static const double focusScaleSelected = 1.06;
  static const double focusScaleNormal = 1.0;
  static const double focusElevation = 16.0;
  static const double focusGlowBlur = 20.0;
  static const double focusGlowSpread = 2.0;

  // ── Icon ─────────────────────────────────────────────────────────────────────
  static const double iconXS = 16.0;
  static const double iconSM = 20.0;
  static const double iconMD = 28.0;
  static const double iconLG = 36.0;
  static const double iconXL = 48.0;
  static const double iconXXL = 64.0;

  // ── AppBar ────────────────────────────────────────────────────────────────────
  static const double appBarHeight = 72.0;
  static const double appBarLogoHeight = 40.0;

  // ── Player ────────────────────────────────────────────────────────────────────
  static const double playerControlsHeight = 80.0;
  static const double playerSeekBarHeight = 6.0;
  static const double playerProgressHeight = 4.0;
  static const double nextVideoPanelHeight = 280.0;

  // ── Badge ─────────────────────────────────────────────────────────────────────
  static const double badgeHeight = 24.0;
  static const double badgePaddingH = 8.0;

  // ── Touch Target (min 48dp untuk aksesibilitas) ───────────────────────────────
  static const double minTouchTarget = 48.0;

  // ── Animasi ───────────────────────────────────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 250);
  static const Duration animSlow = Duration(milliseconds: 400);
  static const Duration splashDuration = Duration(milliseconds: 2500);
  static const Duration autoHideControls = Duration(seconds: 3);
  static const Duration autoPlayCountdown = Duration(seconds: 5);
  static const Duration saveProgressInterval = Duration(seconds: 5);
}
