class AppStrings {
  AppStrings._();

  // ── App ───────────────────────────────────────────────────────────────────────
  static const String appName = 'KidsTV Player';
  static const String appTagline = 'Tontonan Seru untuk Si Kecil';
  static const String appVersion = 'v1.0.0';

  // ── Navigasi ──────────────────────────────────────────────────────────────────
  static const String home = 'Beranda';
  static const String settings = 'Pengaturan';
  static const String back = 'Kembali';
  static const String close = 'Tutup';
  static const String confirm = 'Ya';
  static const String cancel = 'Batal';

  // ── Loading / Error ───────────────────────────────────────────────────────────
  static const String loading = 'Memuat...';
  static const String loadingVideos = 'Memuat video...';
  static const String loadingCategories = 'Memuat kategori...';
  static const String errorLoadData = 'Gagal memuat data';
  static const String errorLoadVideo = 'Gagal memuat video';
  static const String errorNetwork = 'Periksa koneksi internet Anda';
  static const String retry = 'Coba Lagi';
  static const String noVideos = 'Belum ada video';
  static const String noCategories = 'Belum ada kategori';
  static const String noHistory = 'Belum ada riwayat tontonan';

  // ── Home Screen ───────────────────────────────────────────────────────────────
  static const String welcomeTitle = 'Halo! Mau nonton apa hari ini?';
  static const String categoriesTitle = 'Pilih Tontonan';
  static const String continueWatching = 'Lanjutkan Menonton';

  // ── Category Detail ───────────────────────────────────────────────────────────
  static const String episodeLabel = 'Episode';
  static const String episodesCount = 'Episode'; // "25 Episode"
  static const String allEpisodes = 'Semua Episode';

  // ── Video Player ──────────────────────────────────────────────────────────────
  static const String playVideo = 'Putar Video';
  static const String pauseVideo = 'Jeda';
  static const String resumeVideo = 'Lanjutkan';
  static const String nextEpisode = 'Episode Berikutnya';
  static const String previousEpisode = 'Episode Sebelumnya';
  static const String seekForward = '+10 detik';
  static const String seekBackward = '-10 detik';
  static const String autoPlayNext = 'Putar Otomatis';
  static const String autoPlayCountdownText = 'Berikutnya dalam';
  static const String seconds = 'detik';
  static const String upNextLabel = 'Selanjutnya';

  // ── Watch Status ──────────────────────────────────────────────────────────────
  static const String watched = 'Selesai';
  static const String watching = 'Lanjutkan';
  static const String unwatched = 'Belum ditonton';
  static const String newLabel = 'Baru';
  static const String hdLabel = 'HD';

  // ── Settings Screen ───────────────────────────────────────────────────────────
  static const String settingsTitle = 'Pengaturan';
  static const String settingsLanguage = 'Bahasa';
  static const String settingsQuality = 'Kualitas Video';
  static const String settingsAutoPlay = 'Putar Otomatis';
  static const String settingsAutoPlayDesc =
      'Putar episode berikutnya secara otomatis';
  static const String settingsClearCache = 'Hapus Cache';
  static const String settingsClearCacheDesc = 'Hapus data tersimpan sementara';
  static const String settingsClearHistory = 'Hapus Riwayat';
  static const String settingsClearHistoryDesc = 'Hapus semua riwayat tontonan';
  static const String settingsClearHistoryConfirm =
      'Apakah Anda yakin ingin menghapus semua riwayat tontonan?';
  static const String settingsAbout = 'Tentang Aplikasi';
  static const String settingsLanguageId = 'Indonesia';
  static const String settingsLanguageEn = 'English';
  static const String settingsQualityAuto = 'Otomatis';
  static const String settingsQuality720p = '720p (HD)';
  static const String settingsQuality480p = '480p (SD)';
  static const String settingsDone = 'Berhasil disimpan';
  static const String settingsCacheCleared = 'Cache berhasil dihapus';
  static const String settingsHistoryCleared = 'Riwayat berhasil dihapus';

  // ── About ─────────────────────────────────────────────────────────────────────
  static const String aboutTitle = 'KidsTV Player';
  static const String aboutDesc =
      'Aplikasi pemutar video anak-anak untuk Android TV. '
      'Dirancang khusus untuk navigasi remote TV.';
  static const String aboutDeveloper = 'Developer';
  static const String aboutVersion = 'Versi';

  // ── Splash ────────────────────────────────────────────────────────────────────
  static const String splashLoading = 'Menyiapkan tayangan...';

  // ── Keys SharedPreferences ────────────────────────────────────────────────────
  static const String keySettings = 'app_settings';
  static const String keyWatchHistoryPrefix = 'watch_history_';
  static const String keyWatchHistoryAllKeys = 'watch_history_all_keys';
  static const String keyLastCategory = 'last_category';
}
