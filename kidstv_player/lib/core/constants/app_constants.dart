/// Konstanta konfigurasi aplikasi.
/// Ganti [remoteJsonUrl] dengan URL raw GitHub kamu.
class AppConstants {
  AppConstants._();

  // ── Remote JSON ─────────────────────────────────────────────────────────────
  /// URL file videos.json di GitHub Raw.
  /// Format: https://raw.githubusercontent.com/{username}/{repo}/{branch}/{path}
  ///
  /// Cara mendapatkan URL ini:
  /// 1. Buka file videos.json di GitHub
  /// 2. Klik tombol "Raw"
  /// 3. Copy URL dari browser
  ///
  /// Contoh:
  /// https://raw.githubusercontent.com/johndoe/kidstv-data/main/videos.json
  static const String remoteJsonUrl =
      'https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/videos.json';

  // ── Cache ────────────────────────────────────────────────────────────────────
  /// Nama file cache JSON di local storage
  static const String cacheFileName = 'videos_cache.json';

  /// Durasi cache dianggap valid (dalam jam).
  /// Setelah lewat durasi ini, app akan mencoba fetch ulang dari remote.
  static const int cacheMaxAgeHours = 24;

  // ── Asset Fallback ────────────────────────────────────────────────────────────
  /// Path asset JSON bawaan (fallback terakhir jika offline & tidak ada cache)
  static const String assetJsonPath = 'assets/data/videos.json';
}
