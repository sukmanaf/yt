# 🛠️ STEPS - Panduan Langkah Pembuatan KidsTV Player

> Dokumen ini adalah panduan teknis step-by-step untuk membangun aplikasi **KidsTV Player** berdasarkan [PLANNING.md](./PLANNING.md).
> Ikuti urutan ini dari atas ke bawah. Tandai `[x]` setiap langkah yang sudah selesai.

---

## 📋 Checklist Progress

- [x] **PHASE 1** - Inisialisasi & Foundation ✅
- [x] **PHASE 2** - Data Layer (Model + Repository) ✅
- [x] **PHASE 3** - Core UI (Tema, Warna, Widget Dasar) ✅
- [x] **PHASE 4** - Navigation & State Management ✅
- [x] **PHASE 5** - Widgets & Screens ✅
- [x] **PHASE 6** - Video Player ✅
- [x] **PHASE 7** - Settings Screen ✅
- [x] **PHASE 8** - Konfigurasi Android TV ✅
- [x] **PHASE 9** - Testing & Verifikasi ✅
- [x] **PHASE 10** - Build Release ✅

---

## ⚙️ PHASE 1 — Inisialisasi Proyek

### Step 1.1 — Buat Proyek Flutter Baru

```bash
flutter create --org com.kidstv --platforms android kidstv_player
cd kidstv_player
```

### Step 1.2 — Setup `pubspec.yaml`

Ganti isi `pubspec.yaml` dengan dependencies yang dibutuhkan:

```yaml
name: kidstv_player
description: Aplikasi pemutar video anak-anak untuk Android TV
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.4.0
  riverpod_annotation: ^2.3.0

  # Navigation
  go_router: ^12.0.0

  # Video Player
  video_player: ^2.8.0
  chewie: ^1.7.0

  # Image Loading
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0

  # JSON & Storage
  json_annotation: ^4.8.0
  shared_preferences: ^2.2.0
  path_provider: ^2.1.0

  # Utils
  intl: ^0.19.0
  equatable: ^2.0.5

dev_dependencies:
  flutter_test:
    sdk: flutter
  riverpod_generator: ^2.3.0
  build_runner: ^2.4.0
  json_serializable: ^6.7.0
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/data/
    - assets/images/categories/
    - assets/images/videos/
    - assets/icons/
```

### Step 1.3 — Install Dependencies

```bash
flutter pub get
```

### Step 1.4 — Buat Struktur Folder

```bash
mkdir -p lib/core/constants
mkdir -p lib/core/theme
mkdir -p lib/core/utils
mkdir -p lib/core/navigation
mkdir -p lib/data/models
mkdir -p lib/data/repositories
mkdir -p lib/data/datasources
mkdir -p lib/domain/entities
mkdir -p lib/domain/repositories
mkdir -p lib/domain/usecases
mkdir -p lib/presentation/pages
mkdir -p lib/presentation/widgets
mkdir -p lib/presentation/providers
mkdir -p assets/data
mkdir -p assets/images/categories
mkdir -p assets/images/videos
mkdir -p assets/icons
```

### Step 1.5 — Verifikasi

```bash
flutter doctor
flutter analyze
```

---

## 🗂️ PHASE 2 — Data Layer

### Step 2.1 — Buat File JSON Data Utama

**File:** `assets/data/videos.json`

- Isi field: `id`, `name`, `thumbnail`, `description`, `order`, `videos[]`
- Setiap video wajib punya: `id`, `youtubeId`, `title`, `description`, `thumbnail`, `duration`, `quality`, `episodeNumber`, `releaseDate`, `isFavorite`
- Thumbnail: `https://img.youtube.com/vi/{youtubeId}/maxresdefault.jpg`
- Minimal 2 kategori dengan masing-masing minimal 3 video untuk testing

> Lihat contoh struktur JSON lengkap di PLANNING.md bagian "Model Data"

### Step 2.2 — Buat Model `CategoryModel`

**File:** `lib/data/models/category_model.dart`

- Class dengan field: `id`, `name`, `thumbnail`, `description`, `order`, `videos`
- `factory CategoryModel.fromJson()`
- `toJson()`

### Step 2.3 — Buat Model `VideoModel`

**File:** `lib/data/models/video_model.dart`

- Class dengan semua field termasuk watch history fields
- `factory VideoModel.fromJson()` — watch history fields TIDAK dari JSON
- `toJson()`
- `copyWith()` untuk update state
- Getter: `formattedDuration`, `youtubeEmbedUrl`, `thumbnailUrls`, `isCompleted`, `isInProgress`, `watchStatusText`

### Step 2.4 — Buat Model `WatchHistoryModel`

**File:** `lib/data/models/watch_history_model.dart`

- Field: `videoId`, `youtubeId`, `title`, `thumbnail`, `duration`, `watchProgress`, `watchPercentage`, `lastWatchedAt`, `categoryId`, `episodeNumber`
- `factory fromJson()`, `toJson()`
- Getter: `isCompleted`, `isInProgress`

### Step 2.5 — Buat Model `SettingsModel`

**File:** `lib/data/models/settings_model.dart`

- Field: `defaultQuality`, `autoPlayNext`, `language`, `parentalLock`
- `factory fromJson()`, `toJson()`, `copyWith()`

### Step 2.6 — Buat Repository Interface (Domain Layer)

**File:** `lib/domain/repositories/video_repository.dart`

```dart
abstract class VideoRepository {
  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel?> getCategoryById(String id);
  Future<List<VideoModel>> getVideosByCategory(String categoryId);
  Future<VideoModel?> getVideoById(String videoId);
}
```

**File:** `lib/domain/repositories/watch_history_repository.dart`

```dart
abstract class WatchHistoryRepository {
  Future<Map<String, WatchHistoryModel>> getAllHistory();
  Future<void> saveHistory(WatchHistoryModel history);
  Future<void> clearHistory();
  Future<WatchHistoryModel?> getHistoryByVideoId(String videoId);
}
```

### Step 2.7 — Buat Local Data Source

**File:** `lib/data/datasources/local_video_data_source.dart`

- Load `videos.json` dari assets menggunakan `rootBundle.loadString()`
- Parse JSON ke `List<CategoryModel>`
- Handle error: file tidak ditemukan, JSON invalid

### Step 2.8 — Buat Repository Implementation

**File:** `lib/data/repositories/video_repository_impl.dart`
- Implementasi `VideoRepository`
- Gunakan `LocalVideoDataSource` sebagai sumber data

**File:** `lib/data/repositories/watch_history_repository_impl.dart`
- Gunakan `SharedPreferences` untuk menyimpan riwayat
- Key format: `watch_history_{videoId}`

### Step 2.9 — Buat Use Cases

**File:** `lib/domain/usecases/get_categories.dart`
**File:** `lib/domain/usecases/get_videos_by_category.dart`
**File:** `lib/domain/usecases/save_watch_history.dart`
**File:** `lib/domain/usecases/get_watch_history.dart`

Setiap use case berisi 1 method `execute()` yang memanggil repository.

### Verifikasi Phase 2

```bash
flutter analyze lib/data lib/domain
```

---

## 🎨 PHASE 3 — Core Theme & Constants

### Step 3.1 — Buat `AppColors`

**File:** `lib/core/constants/app_colors.dart`

```dart
class AppColors {
  static const primary = Color(0xFF00A8E8);       // Biru cerah
  static const primaryLight = Color(0xFF4FC3F7);
  static const primaryDark = Color(0xFF0288D1);
  static const secondary = Color(0xFFFFD600);      // Kuning cerah
  static const secondaryLight = Color(0xFFFFEB3B);
  static const accent = Color(0xFFE91E63);         // Merah muda
  static const accentLight = Color(0xFFF06292);
  static const background = Color(0xFFF5F5F5);
  static const surface = Color(0xFFFFFFFF);
  static const cardBackground = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  static const textOnPrimary = Color(0xFFFFFFFF);
  static const focusBorder = Color(0xFFFFD600);    // PENTING untuk TV
  static const focusGlow = Color(0x44FFD600);
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFF9800);
  static const error = Color(0xFFF44336);
}
```

### Step 3.2 — Buat `AppDimensions`

**File:** `lib/core/constants/app_dimensions.dart`

- Card sizes untuk category dan video card
- Spacing: `XS` (8), `SM` (12), `MD` (16), `LG` (24), `XL` (32), `XXL` (48)
- Border radius SM/MD/LG/XL
- Focus border width: 4.0
- Icon sizes: SM (20), MD (28), LG (36), XL (48)

### Step 3.3 — Buat `AppStrings`

**File:** `lib/core/constants/app_strings.dart`

- Semua string statis: `appName`, `loading`, `errorLoadData`, `noVideos`, `settings`, `back`, `playVideo`, `nextEpisode`, `watched`, `watching`, `unwatched`

### Step 3.4 — Buat `AppTextStyles`

**File:** `lib/core/theme/app_text_styles.dart`

- Font size besar (min 14sp, ideal 18-32sp untuk TV)
- `headlineLarge` (32), `headlineMedium` (28), `headlineSmall` (24)
- `titleLarge` (22), `titleMedium` (20), `titleSmall` (18)
- `bodyLarge` (18), `bodyMedium` (16), `bodySmall` (14)
- `labelLarge` (16, bold)

### Step 3.5 — Buat `AppTheme`

**File:** `lib/core/theme/app_theme.dart`

- `ThemeData` utama menggunakan `AppColors` dan `AppTextStyles`
- Material 3 style
- Custom `CardTheme`, `AppBarTheme`, `ElevatedButtonTheme`

---

## 🧭 PHASE 4 — Navigation & State Management

### Step 4.1 — Setup Riverpod Providers

**File:** `lib/presentation/providers/video_provider.dart`

```dart
final videoRepositoryProvider = Provider<VideoRepository>(...);
final categoriesProvider = FutureProvider<List<CategoryModel>>(...);
final selectedCategoryProvider = StateProvider<CategoryModel?>((ref) => null);
final selectedVideoProvider = StateProvider<VideoModel?>((ref) => null);
```

**File:** `lib/presentation/providers/settings_provider.dart`

```dart
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsModel>(...);
```

**File:** `lib/presentation/providers/watch_history_provider.dart`

```dart
final watchHistoryProvider = StateNotifierProvider<WatchHistoryNotifier, Map<String, WatchHistoryModel>>(...);
```

### Step 4.2 — Setup GoRouter

**File:** `lib/core/navigation/app_router.dart`

| Path | Screen |
|------|--------|
| `/` | `SplashScreen` |
| `/home` | `HomeScreen` |
| `/category/:id` | `CategoryDetailScreen` |
| `/player/:videoId` | `VideoPlayerScreen` |
| `/settings` | `SettingsScreen` |

### Step 4.3 — Buat `TVFocusManager`

**File:** `lib/core/navigation/tv_focus_manager.dart`

- Handle navigasi grid D-pad (atas/bawah/kiri/kanan)
- Wrap-around logic (kanan paling → kiri paling)
- Focus restoration saat back dari detail screen
- Method: `navigateUp()`, `navigateDown()`, `navigateLeft()`, `navigateRight()`

### Step 4.4 — Update `main.dart`

```dart
void main() {
  runApp(
    const ProviderScope(
      child: KidsTVApp(),
    ),
  );
}

class KidsTVApp extends ConsumerWidget {
  const KidsTVApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'KidsTV Player',
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
```

---

## 🖼️ PHASE 5 — Widgets & Screens

### Step 5.1 — Buat `FocusableWidget`

**File:** `lib/presentation/widgets/focusable_widget.dart`

- Deteksi focus → tampilkan border kuning + scale animation + glow shadow
- Handle `KeyEvent` untuk OK/Enter → panggil `onEnter`
- Animasi: `AnimatedContainer` dengan scale + border transition

### Step 5.2 — Buat `LoadingShimmer`

**File:** `lib/presentation/widgets/loading_shimmer.dart`

- Gunakan package `shimmer`
- `CategoryCardShimmer` dan `VideoCardShimmer`
- Tampilkan saat data sedang loading

### Step 5.3 — Buat `CategoryCard`

**File:** `lib/presentation/widgets/category_card.dart`

```
┌──────────────┐
│   Thumbnail  │  ← CachedNetworkImage, aspect ratio 1:1
│  (gambar)    │
├──────────────┤
│ Nama Kategori│  ← Text bold, max 2 lines
│ X Video      │  ← Subtitle jumlah video
└──────────────┘
```

- `isFocused`: border kuning 4px + scale 1.05x + box shadow glow
- Error handler → tampilkan icon default jika thumbnail gagal load

### Step 5.4 — Buat `VideoCard`

**File:** `lib/presentation/widgets/video_card.dart`

```
┌────────────────────────┐
│     Thumbnail (16:9)   │  ← CachedNetworkImage
│  [HD] [Ep.1] [✓/👁]   │  ← Badge overlay
├────────────────────────┤
│ Judul Episode          │  ← max 2 lines
│ 12:30 · 👁 Lanjutkan  │  ← durasi + status
│ ████░░░░░░             │  ← progress bar (jika in-progress)
└────────────────────────┘
```

- Badge: `✓` hijau (selesai), `👁` biru (belum), progress bar oranye (lanjutkan)

### Step 5.5 — Buat `SplashScreen`

**File:** `lib/presentation/pages/splash_screen.dart`

- Logo KidsTV Player + animasi scale-in 0.5s
- Background gradient biru-kuning
- Auto-navigate ke `/home` setelah 2.5 detik
- Preload data categories di background

### Step 5.6 — Buat `HomeScreen`

**File:** `lib/presentation/pages/home_screen.dart`

```
[AppBar: KidsTV Player logo + Settings icon]
[GridView: 4 kolom CategoryCard]
```

- `GridView.builder` dengan `crossAxisCount: 4`
- D-pad navigation antar card
- `Enter` → navigate ke `/category/:id`
- Loading → `CategoryCardShimmer` x8
- Error → error widget + retry button

### Step 5.7 — Buat `CategoryDetailScreen`

**File:** `lib/presentation/pages/category_detail_screen.dart`

```
[AppBar: ← Back + Nama Kategori (X Episode)]
[GridView: 2 kolom VideoCard]
```

- Sort video: unwatched di atas, watched di bawah
- `GridView.builder` dengan `crossAxisCount: 2`
- Watch history diambil dari `watchHistoryProvider`
- `Enter` → navigate ke `/player/:videoId`

---

## 🎬 PHASE 6 — Video Player

### Step 6.1 — Pilih Pendekatan Pemutar YouTube

> **PENTING:** `video_player` tidak bisa memutar YouTube langsung.
> Pilih salah satu:

**Opsi A — `youtube_player_flutter` (Recommended):**

```bash
flutter pub add youtube_player_flutter
```

**Opsi B — `webview_flutter` + YouTube IFrame API:**

```bash
flutter pub add webview_flutter
```

URL embed: `https://www.youtube.com/embed/{youtubeId}?autoplay=1&enablejsapi=1`

### Step 6.2 — Buat `VideoPlayerScreen`

**File:** `lib/presentation/pages/video_player_screen.dart`

```
[Fullscreen Video]
[Controls Bar - auto-hide 3 detik]
  [◀◀] [⏮] [⏯] [⏭] [▶▶]
  [00:00 / 12:30]  [HD] [🔊] [⛶]
[Next Video Panel - muncul saat tekan BAWAH]
  [Daftar video terkait, sorted: unwatched dahulu]
```

D-pad mapping di player:

| Tombol | Aksi |
|--------|------|
| OK/Enter | Play/Pause |
| Kiri | Seek -10 detik |
| Kanan | Seek +10 detik |
| Atas | Tutup panel / Volume Up |
| Bawah | Buka Next Video Panel |
| Back | Simpan progress → Kembali |

### Step 6.3 — Implementasi Watch History

Simpan progress setiap 5 detik saat video berjalan:

```dart
void _saveProgress(String videoId, Duration position, Duration total) {
  final percentage = position.inSeconds / total.inSeconds;
  final history = WatchHistoryModel(
    videoId: videoId,
    watchProgress: position.inSeconds,
    watchPercentage: percentage,
    lastWatchedAt: DateTime.now(),
    // field lainnya...
  );
  ref.read(watchHistoryProvider.notifier).save(history);
}
```

### Step 6.4 — Auto-Play Next Episode

- Saat video selesai (watchPercentage >= 0.9):
  - Tampilkan countdown 5 detik "Episode berikutnya: [judul]"
  - Auto-navigate ke video berikutnya
  - User bisa cancel dengan menekan Back

---

## ⚙️ PHASE 7 — Settings Screen

### Step 7.1 — Buat `SettingsScreen`

**File:** `lib/presentation/pages/settings_screen.dart`

Opsi settings:
- **Bahasa:** Indonesia / English (toggle)
- **Kualitas Video:** Auto / 720p / 480p (pilihan)
- **Auto-play Next:** On / Off (switch)
- **Hapus Cache:** tombol + konfirmasi dialog
- **About App:** versi, developer

Simpan semua settings ke `SharedPreferences` via `settingsProvider`.

---

## 📱 PHASE 8 — Konfigurasi Android TV

### Step 8.1 — Update `AndroidManifest.xml`

**File:** `android/app/src/main/AndroidManifest.xml`

Tambahkan sebelum tag `<application>`:
```xml
<uses-feature android:name="android.software.leanback" android:required="true" />
<uses-feature android:name="android.hardware.touchscreen" android:required="false" />
<uses-permission android:name="android.permission.INTERNET" />
```

Pada tag `<activity>`:
```xml
android:theme="@style/Theme.Leanback"
android:screenOrientation="landscape"
android:configChanges="orientation|keyboardHidden|screenSize"
```

Dalam `<intent-filter>`:
```xml
<category android:name="android.intent.category.LEANBACK_LAUNCHER" />
```

Pada `<application>`:
```xml
android:banner="@drawable/tv_banner"
```

### Step 8.2 — Buat TV Banner

- Ukuran: **320x180 px**
- Simpan di: `android/app/src/main/res/drawable/tv_banner.png`
- Konten: Logo KidsTV Player + background cerah

### Step 8.3 — Update `build.gradle`

**File:** `android/app/build.gradle`

```gradle
android {
    defaultConfig {
        minSdkVersion 21    // Wajib untuk Android TV
        targetSdkVersion 35
    }
}
```

---

## 🧪 PHASE 9 — Testing & Verifikasi

### Step 9.1 — Run di Emulator/Device

```bash
# Cek device tersambung
flutter devices

# Run di device
flutter run -d <device-id>
```

### Step 9.2 — Checklist Testing Navigasi D-Pad

- [ ] D-pad bergerak antar kategori di Home Screen
- [ ] Enter membuka Category Detail
- [ ] D-pad bergerak antar video di Category Detail
- [ ] Enter membuka Video Player
- [ ] Back kembali ke screen sebelumnya
- [ ] D-pad di player: kiri/kanan seek, bawah buka panel
- [ ] Next Video Panel muncul dan bisa dipilih

### Step 9.3 — Checklist Testing Data

- [ ] Categories termuat dari `videos.json`
- [ ] Thumbnails YouTube tampil (atau fallback placeholder)
- [ ] Watch history tersimpan antar sesi
- [ ] Settings tersimpan dan diterapkan

### Step 9.4 — Analyze & Format

```bash
flutter analyze
flutter format lib/
```

### Step 9.5 — Build APK Testing

```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

---

## 🚀 PHASE 10 — Build Release

### Step 10.1 — Buat Keystore (Sekali Saja)

```bash
keytool -genkey -v \
  -keystore ~/kidstv_keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias kidstv
```

### Step 10.2 — Konfigurasi Signing

**File:** `android/app/build.gradle`

```gradle
android {
    signingConfigs {
        release {
            keyAlias 'kidstv'
            keyPassword 'your_key_password'
            storeFile file('/path/to/kidstv_keystore.jks')
            storePassword 'your_store_password'
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### Step 10.3 — Build APK / AAB

```bash
# APK untuk testing langsung di device
flutter build apk --release

# AAB untuk Google Play Store
flutter build appbundle --release
```

---

## 📁 File Checklist Lengkap

### Foundation
- [ ] `pubspec.yaml`
- [ ] `lib/main.dart`

### Core Layer
- [ ] `lib/core/constants/app_colors.dart`
- [ ] `lib/core/constants/app_dimensions.dart`
- [ ] `lib/core/constants/app_strings.dart`
- [ ] `lib/core/theme/app_text_styles.dart`
- [ ] `lib/core/theme/app_theme.dart`
- [ ] `lib/core/navigation/app_router.dart`
- [ ] `lib/core/navigation/tv_focus_manager.dart`

### Data Layer
- [ ] `assets/data/videos.json`
- [ ] `lib/data/models/category_model.dart`
- [ ] `lib/data/models/video_model.dart`
- [ ] `lib/data/models/watch_history_model.dart`
- [ ] `lib/data/models/settings_model.dart`
- [ ] `lib/data/datasources/local_video_data_source.dart`
- [ ] `lib/data/repositories/video_repository_impl.dart`
- [ ] `lib/data/repositories/watch_history_repository_impl.dart`

### Domain Layer
- [ ] `lib/domain/repositories/video_repository.dart`
- [ ] `lib/domain/repositories/watch_history_repository.dart`
- [ ] `lib/domain/usecases/get_categories.dart`
- [ ] `lib/domain/usecases/get_videos_by_category.dart`
- [ ] `lib/domain/usecases/save_watch_history.dart`
- [ ] `lib/domain/usecases/get_watch_history.dart`

### State Management
- [ ] `lib/presentation/providers/video_provider.dart`
- [ ] `lib/presentation/providers/settings_provider.dart`
- [ ] `lib/presentation/providers/watch_history_provider.dart`

### Widgets
- [ ] `lib/presentation/widgets/focusable_widget.dart`
- [ ] `lib/presentation/widgets/loading_shimmer.dart`
- [ ] `lib/presentation/widgets/category_card.dart`
- [ ] `lib/presentation/widgets/video_card.dart`
- [ ] `lib/presentation/widgets/video_player_widget.dart`
- [ ] `lib/presentation/widgets/custom_app_bar.dart`

### Screens / Pages
- [ ] `lib/presentation/pages/splash_screen.dart`
- [ ] `lib/presentation/pages/home_screen.dart`
- [ ] `lib/presentation/pages/category_detail_screen.dart`
- [ ] `lib/presentation/pages/video_player_screen.dart`
- [ ] `lib/presentation/pages/settings_screen.dart`

### Android Config
- [ ] `android/app/src/main/AndroidManifest.xml`
- [ ] `android/app/src/main/res/drawable/tv_banner.png` (320x180 px)

---

## 💡 Catatan Penting

### YouTube Playback
`video_player` package **tidak bisa** memutar YouTube langsung. Gunakan:
- `youtube_player_flutter` — Package khusus YouTube, lebih mudah
- `webview_flutter` + IFrame API — Lebih fleksibel tapi lebih kompleks

### Thumbnail YouTube (Tanpa API Key)
Format URL thumbnail: `https://img.youtube.com/vi/{youtubeId}/maxresdefault.jpg`

Fallback chain jika gagal: `maxresdefault` → `hqdefault` → `mqdefault` → `default`

### D-Pad Navigation
Selalu test navigasi remote TV dari awal development. Focus management di Flutter Android TV bisa tricky jika tidak dihandle dengan benar dari awal.

### Urutan Pengerjaan yang Disarankan
1. Selesaikan data layer dulu (JSON + Models)
2. Test data terbaca dengan benar (`flutter test`)
3. Baru lanjut ke UI
4. Test di emulator Android TV sedini mungkin

---

*File ini akan diupdate seiring progress pengembangan. Dibuat: 2026-08-07*
