# Planning Aplikasi Pemutar Video Android TV untuk Anak-Anak (Flutter)

## 📋 Ringkasan Proyek

**Nama Aplikasi:** KidsTV Player  
**Platform:** Android TV (STB/Set-Top Box)  
**Framework:** Flutter  
**Target Pengguna:** Anak-anak (2-12 tahun)  
**Bahasa:** Indonesia  

---

## 🎯 Tujuan Utama

Membuat aplikasi pemutar video yang:
- Mudah dinavigasi dengan remote TV (D-pad navigation)
- UI yang ramah anak (warna cerah, ikon besar, font besar)
- Menyimpan data video di file JSON lokal (hanya metadata: ID YouTube, judul, thumbnail)
- Mendukung kategori video (Doraemon, Upin Ipin, dll)
- Memutar video dari **YouTube** (menggunakan YouTube Player/iframe)
- Thumbnail & judul diambil otomatis dari YouTube (via YouTube Data API atau parsing)

---

## 🏗️ Arsitektur Aplikasi

### Pola Desain: Clean Architecture + MVVM
```
lib/
├── main.dart                 # Entry point
├── core/
│   ├── constants/            # Konstanta app (warna, ukuran, key)
│   ├── theme/                # Theme data (light/dark, kid-friendly)
│   ├── utils/                # Helper functions
│   └── navigation/           # Router/navigation service
├── data/
│   ├── models/               # Data models (Video, Category)
│   ├── repositories/         # Repository implementations
│   └── datasources/          # Local JSON data source
├── domain/
│   ├── entities/             # Business entities
│   ├── repositories/         # Repository interfaces
│   └── usecases/             # Business logic
└── presentation/
    ├── pages/                # UI Pages
    ├── widgets/              # Reusable widgets
    ├── providers/            # State management (Provider/Riverpod)
    └── themes/               # Page-specific themes
```

---

## 📱 Struktur Halaman (Screens)

### 1. **Splash Screen** (`splash_screen.dart`)
- Logo aplikasi + animasi loading
- Durasi: 2-3 detik
- Auto-navigate ke Home

### 2. **Home Screen** (`home_screen.dart`) - **UTAMA**
```
┌─────────────────────────────────────────────────────────┐
│  📺 KidsTV Player                    [Profil] [Setting] │
├─────────────────────────────────────────────────────────┤
│                                                         │
│   ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐   │
│   │ 📺      │  │ 📺      │  │ 📺      │  │ 📺      │   │
│   │ Doraemon│  │ Upin    │  │ SpongeBob│ │ Adit    │   │
│   └─────────┘  └─────────┘  └─────────┘  └─────────┘   │
│                                                         │
│   ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐   │
│   │ 📺      │  │ 📺      │  │ 📺      │  │ 📺      │   │
│   │ BoBoiBoy│  │ Ejen Ali│  │ Omar    │  │ Hana    │   │
│   └─────────┘  └─────────┘  └─────────┘  └─────────┘   │
│                                                         │
└─────────────────────────────────────────────────────────┘
```
- **Grid 4 kolom** (landscape TV)
- Focus highlight yang jelas (border warna cerah)
- Navigasi D-pad: Atas/Bawah/Kiri/Kanan
- Enter/OK → buka Category Detail

### 3. **Category Detail Screen** (`category_detail_screen.dart`)
```
┌─────────────────────────────────────────────────────────┐
│  ← Back    Doraemon (25 Episode)                        │
├─────────────────────────────────────────────────────────┤
│                                                         │
│   ┌─────────────────────┐  ┌─────────────────────┐     │
│   │ 🎬 Ep 1: Nobita...  │  │ 🎬 Ep 2: Doraemon...│     │
│   │ 12:30  |  HD        │  │ 15:45  |  HD        │     │
│   └─────────────────────┘  └─────────────────────┘     │
│                                                         │
│   ┌─────────────────────┐  ┌─────────────────────┐     │
│   │ 🎬 Ep 3: Shizuka... │  │ 🎬 Ep 4: Gian...    │     │
│   │ 11:20  |  HD        │  │ 14:10  |  HD        │     │
│   └─────────────────────┘  └─────────────────────┘     │
│                                                         │
└─────────────────────────────────────────────────────────┘
```
- **Grid 2 kolom** (lebih lebar untuk thumbnail + info)
- Menampilkan: Thumbnail, Judul, Durasi, Kualitas
- Enter/OK → buka Video Player

### 4. **Video Player Screen** (`video_player_screen.dart`)
```
┌─────────────────────────────────────────────────────────┐
│  ← Back    Doraemon - Episode 1                    [⋮]  │
├─────────────────────────────────────────────────────────┤
│                                                         │
│                    ████████████████                     │
│                    █  VIDEO PLAYER  █                     │
│                    ████████████████                     │
│                                                         │
│  ◀◀  ⏮  ⏯  ⏭  ▶▶    00:00 / 12:30    HD  🔊  ⛶      │
│                                                         │
│  ┌─────────────────────────────────────────────────┐   │  ← SLIDE UP dari bawah (tekan BAWAH)
│  │ ▶ Berikutnya                                    │   │
│  │ ┌────┐ Ep 2: Doraemon & Nobita...  15:45  👁   │   │
│  │ ┌────┐ Ep 3: Shizuka & Doraemon...  11:20  ✓   │   │
│  │ ┌────┐ Ep 4: Gian & Suneo...       14:10  ✓   │   │
│  │ ┌────┐ Ep 5: Nobita Exam...        12:30       │   │
│  └─────────────────────────────────────────────────┘   │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

**Fitur Next Video List (Tekan BAWAH pada Remote):**
- Panel slide-up dari bawah (bottom sheet) menampilkan daftar video terkait
- **Urutan sorting:**
  1. Video **belum ditonton** (unwatched) - di atas
  2. Video **terbaru** (berdasarkan releaseDate/episodeNumber) - di atas
  3. Video **sudah ditonton** (watched) - dipindah ke **belakang/bawah**
- **Indikator status:**
  - `👁` atau badge "Baru" = Belum ditonton
  - `✓` atau badge "Selesai" = Sudah ditonton
  - Progress bar kecil di thumbnail (jika ditengah-tengah)
- Navigasi D-pad di panel: Atas/Bawah pilih video, OK = putar, Kembali/Atas = tutup panel
- Auto-close panel setelah memilih video atau timeout 5 detik

- Fullscreen video player (YouTube Player / WebView)
- Controls: Play/Pause, Seek (±10s), Volume, Fullscreen, Next Episode
- Auto-play next episode (configurable di Settings)
- Landscape orientation lock
- **Watch history tracking** (simpan ke SharedPreferences/local JSON)

### 5. **Settings Screen** (`settings_screen.dart`)
- Bahasa (ID/EN)
- Kualitas video default (Auto/720p/480p)
- Auto-play next episode (On/Off)
- Clear cache
- About app

---

## 📦 Model Data (JSON Structure)

### File: `assets/data/videos.json`

```json
{
  "categories": [
    {
      "id": "doraemon",
      "name": "Doraemon",
      "thumbnail": "https://img.youtube.com/vi/PLQGWJQv7dA/maxresdefault.jpg",
      "description": "Petualangan Doraemon dan Nobita",
      "order": 1,
      "videos": [
        {
          "id": "doraemon_ep1",
          "youtubeId": "dQw4w9WgXcQ",
          "title": "Episode 1: Nobita dan Mesin Waktu",
          "description": "Nobita menemukan mesin waktu di laci Doraemon",
          "thumbnail": "https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg",
          "duration": 750,
          "quality": "HD",
          "episodeNumber": 1,
          "releaseDate": "2024-01-15",
          "isFavorite": false
        },
        {
          "id": "doraemon_ep2",
          "youtubeId": "jNQXAC9IVRw",
          "title": "Episode 2: Doraemon dan Nobita",
          "description": "Doraemon membantu Nobita mengerjakan PR",
          "thumbnail": "https://img.youtube.com/vi/jNQXAC9IVRw/maxresdefault.jpg",
          "duration": 945,
          "quality": "HD",
          "episodeNumber": 2,
          "releaseDate": "2024-01-16",
          "isFavorite": false
        }
      ]
    },
    {
      "id": "upin_ipin",
      "name": "Upin & Ipin",
      "thumbnail": "https://img.youtube.com/vi/PLQGWJQv7dB/maxresdefault.jpg",
      "description": "Kisah kembar Upin dan Ipin di Kampung Durian Runtuh",
      "order": 2,
      "videos": [
        {
          "id": "upin_ipin_ep1",
          "youtubeId": "9bZkp7q19f0",
          "title": "Episode 1: Hari Pertama Sekolah",
          "description": "Upin dan Ipin hari pertama ke tadika",
          "thumbnail": "https://img.youtube.com/vi/9bZkp7q19f0/maxresdefault.jpg",
          "duration": 1200,
          "quality": "HD",
          "episodeNumber": 1,
          "releaseDate": "2024-01-10",
          "isFavorite": false
        }
      ]
    }
  ],
  "settings": {
    "defaultQuality": "auto",
    "autoPlayNext": true,
    "language": "id",
    "parentalLock": false,
    "youtubeApiKey": "YOUR_YOUTUBE_API_KEY_HERE"
  }
}
```

**Catatan:**
- `youtubeId`: ID video YouTube (11 karakter), contoh: `dQw4w9WgXcQ` dari URL `https://www.youtube.com/watch?v=dQw4w9WgXcQ`
- `thumbnail`: Menggunakan YouTube thumbnail URL otomatis: `https://img.youtube.com/vi/{youtubeId}/maxresdefault.jpg` (atau `hqdefault.jpg`, `mqdefault.jpg`, `default.jpg`) - **TIDAK butuh API Key**
- `videoUrl` **dihapus** - tidak perlu karena video diputar via YouTube Player
- `youtubeApiKey`: **OPSIONAL** - Hanya butuh jika ingin **auto-fetch metadata** (judul, deskripsi, durasi) dari YouTube Data API v3. Jika data sudah diisi manual di JSON, **TIDAK PERLU API Key**.

**2 Cara Penggunaan:**
1. **Tanpa API Key (Recommended untuk MVP)**: Isi manual `title`, `description`, `duration`, `thumbnail` di JSON. Thumbnail tetap pakai URL YouTube standar.
2. **Dengan API Key**: Bisa buat script/admin panel untuk auto-sync metadata dari YouTube channel/playlist.

### Model Classes (Dart)

```dart
// lib/data/models/category_model.dart
class CategoryModel {
  final String id;
  final String name;
  final String thumbnail; // YouTube thumbnail URL
  final String description;
  final int order;
  final List<VideoModel> videos;

  CategoryModel({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
    required this.order,
    required this.videos,
  });
  
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      thumbnail: json['thumbnail'] as String,
      description: json['description'] as String,
      order: json['order'] as int,
      videos: (json['videos'] as List<dynamic>)
          .map((e) => VideoModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'thumbnail': thumbnail,
      'description': description,
      'order': order,
      'videos': videos.map((e) => e.toJson()).toList(),
    };
  }
}

// lib/data/models/video_model.dart
class VideoModel {
  final String id;
  final String youtubeId; // YouTube Video ID (11 chars)
  final String title;
  final String description;
  final String thumbnail; // YouTube thumbnail URL
  final int duration; // dalam detik
  final String quality;
  final int episodeNumber;
  final DateTime releaseDate;
  final bool isFavorite;
  
  // Watch History Fields (disimpan di SharedPreferences/local storage, bukan di JSON)
  final bool isWatched;
  final int watchProgress; // detik terakhir ditonton
  final DateTime? lastWatchedAt;
  final double watchPercentage; // 0.0 - 1.0

  VideoModel({
    required this.id,
    required this.youtubeId,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.duration,
    required this.quality,
    required this.episodeNumber,
    required this.releaseDate,
    this.isFavorite = false,
    this.isWatched = false,
    this.watchProgress = 0,
    this.lastWatchedAt,
    this.watchPercentage = 0.0,
  });
  
  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'] as String,
      youtubeId: json['youtubeId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      thumbnail: json['thumbnail'] as String,
      duration: json['duration'] as int,
      quality: json['quality'] as String,
      episodeNumber: json['episodeNumber'] as int,
      releaseDate: DateTime.parse(json['releaseDate'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
      // Watch history fields tidak dari JSON, akan di-load dari SharedPreferences
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'youtubeId': youtubeId,
      'title': title,
      'description': description,
      'thumbnail': thumbnail,
      'duration': duration,
      'quality': quality,
      'episodeNumber': episodeNumber,
      'releaseDate': releaseDate.toIso8601String().split('T').first,
      'isFavorite': isFavorite,
    };
  }
  
  // Copy with untuk update watch history
  VideoModel copyWith({
    String? id,
    String? youtubeId,
    String? title,
    String? description,
    String? thumbnail,
    int? duration,
    String? quality,
    int? episodeNumber,
    DateTime? releaseDate,
    bool? isFavorite,
    bool? isWatched,
    int? watchProgress,
    DateTime? lastWatchedAt,
    double? watchPercentage,
  }) {
    return VideoModel(
      id: id ?? this.id,
      youtubeId: youtubeId ?? this.youtubeId,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnail: thumbnail ?? this.thumbnail,
      duration: duration ?? this.duration,
      quality: quality ?? this.quality,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      releaseDate: releaseDate ?? this.releaseDate,
      isFavorite: isFavorite ?? this.isFavorite,
      isWatched: isWatched ?? this.isWatched,
      watchProgress: watchProgress ?? this.watchProgress,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      watchPercentage: watchPercentage ?? this.watchPercentage,
    );
  }
  
  String get formattedDuration {
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }
  
  // Helper: Generate YouTube embed URL
  String get youtubeEmbedUrl => 'https://www.youtube.com/embed/$youtubeId?enablejsapi=1&origin=https://yourdomain.com';
  
  // Helper: Generate YouTube watch URL
  String get youtubeWatchUrl => 'https://www.youtube.com/watch?v=$youtubeId';
  
  // Helper: Generate thumbnail URLs (fallback chain)
  List<String> get thumbnailUrls => [
    'https://img.youtube.com/vi/$youtubeId/maxresdefault.jpg',
    'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg',
    'https://img.youtube.com/vi/$youtubeId/mqdefault.jpg',
    'https://img.youtube.com/vi/$youtubeId/default.jpg',
  ];
  
  // Watch History Helpers
  bool get isCompleted => watchPercentage >= 0.9; // 90% dianggap selesai
  bool get isInProgress => watchProgress > 0 && !isCompleted;
  
  String get watchStatusText {
    if (isCompleted) return 'Selesai';
    if (isInProgress) return 'Lanjutkan';
    return 'Belum ditonton';
  }
  
  String get formattedWatchProgress {
    final minutes = watchProgress ~/ 60;
    final seconds = watchProgress % 60;
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }
}

// lib/data/models/watch_history_model.dart
class WatchHistoryModel {
  final String videoId;
  final String youtubeId;
  final String title;
  final String thumbnail;
  final int duration;
  final int watchProgress; // detik
  final double watchPercentage; // 0.0 - 1.0
  final DateTime lastWatchedAt;
  final String categoryId;
  final int episodeNumber;

  WatchHistoryModel({
    required this.videoId,
    required this.youtubeId,
    required this.title,
    required this.thumbnail,
    required this.duration,
    required this.watchProgress,
    required this.watchPercentage,
    required this.lastWatchedAt,
    required this.categoryId,
    required this.episodeNumber,
  });
  
  factory WatchHistoryModel.fromJson(Map<String, dynamic> json) {
    return WatchHistoryModel(
      videoId: json['videoId'] as String,
      youtubeId: json['youtubeId'] as String,
      title: json['title'] as String,
      thumbnail: json['thumbnail'] as String,
      duration: json['duration'] as int,
      watchProgress: json['watchProgress'] as int,
      watchPercentage: (json['watchPercentage'] as num).toDouble(),
      lastWatchedAt: DateTime.parse(json['lastWatchedAt'] as String),
      categoryId: json['categoryId'] as String,
      episodeNumber: json['episodeNumber'] as int,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'videoId': videoId,
      'youtubeId': youtubeId,
      'title': title,
      'thumbnail': thumbnail,
      'duration': duration,
      'watchProgress': watchProgress,
      'watchPercentage': watchPercentage,
      'lastWatchedAt': lastWatchedAt.toIso8601String(),
      'categoryId': categoryId,
      'episodeNumber': episodeNumber,
    };
  }
  
  bool get isCompleted => watchPercentage >= 0.9;
  bool get isInProgress => watchProgress > 0 && !isCompleted;
}
```

---

## 🎨 Desain UI/UX - Khusus Anak & TV

### Warna Tema (Kid-Friendly)
```dart
// lib/core/theme/app_colors.dart
class AppColors {
  // Primary - Biru cerah (Doraemon style)
  static const primary = Color(0xFF00A8E8);
  static const primaryLight = Color(0xFF4FC3F7);
  static const primaryDark = Color(0xFF0288D1);
  
  // Secondary - Kuning cerah
  static const secondary = Color(0xFFFFD600);
  static const secondaryLight = Color(0xFFFFEB3B);
  
  // Accent - Merah muda (Upin Ipin)
  static const accent = Color(0xFFE91E63);
  static const accentLight = Color(0xFFF06292);
  
  // Background
  static const background = Color(0xFFF5F5F5);
  static const surface = Color(0xFFFFFFFF);
  static const cardBackground = Color(0xFFFFFFFF);
  
  // Text
  static const textPrimary = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  static const textOnPrimary = Color(0xFFFFFFFF);
  
  // Focus/Selection (PENTING untuk TV)
  static const focusBorder = Color(0xFFFFD600); // Kuning terang
  static const focusGlow = Color(0x44FFD600);
  
  // Status
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFF9800);
  static const error = Color(0xFFF44336);
}
```

### Tipografi (Besar & Jelas)
```dart
// lib/core/theme/app_text_styles.dart
class AppTextStyles {
  // TV jarak jauh - font besar
  static const headlineLarge = TextStyle(
    fontSize: 32, fontWeight: FontWeight.bold, 
    color: AppColors.textPrimary, letterSpacing: 0.5
  );
  static const headlineMedium = TextStyle(
    fontSize: 28, fontWeight: FontWeight.w600, 
    color: AppColors.textPrimary
  );
  static const headlineSmall = TextStyle(
    fontSize: 24, fontWeight: FontWeight.w600, 
    color: AppColors.textPrimary
  );
  
  static const titleLarge = TextStyle(
    fontSize: 22, fontWeight: FontWeight.w500, 
    color: AppColors.textPrimary
  );
  static const titleMedium = TextStyle(
    fontSize: 20, fontWeight: FontWeight.w500, 
    color: AppColors.textPrimary
  );
  static const titleSmall = TextStyle(
    fontSize: 18, fontWeight: FontWeight.w500, 
    color: AppColors.textPrimary
  );
  
  static const bodyLarge = TextStyle(
    fontSize: 18, fontWeight: FontWeight.normal, 
    color: AppColors.textPrimary
  );
  static const bodyMedium = TextStyle(
    fontSize: 16, fontWeight: FontWeight.normal, 
    color: AppColors.textSecondary
  );
  static const bodySmall = TextStyle(
    fontSize: 14, fontWeight: FontWeight.normal, 
    color: AppColors.textSecondary
  );
  
  // Label untuk badge
  static const labelLarge = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w600, 
    color: AppColors.textOnPrimary
  );
}
```

### Dimensi & Spacing (TV Friendly)
```dart
// lib/core/constants/app_dimensions.dart
class AppDimensions {
  // Grid
  static const double categoryCardWidth = 280.0;
  static const double categoryCardHeight = 380.0;
  static const double categoryCardAspectRatio = 280 / 380;
  
  static const double videoCardWidth = 560.0;
  static const double videoCardHeight = 315.0; // 16:9
  static const double videoCardAspectRatio = 16 / 9;
  
  // Spacing
  static const double spacingXS = 8.0;
  static const double spacingSM = 12.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  
  // Border Radius
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 999.0;
  
  // Focus Border
  static const double focusBorderWidth = 4.0;
  
  // Icon Sizes
  static const double iconSM = 20.0;
  static const double iconMD = 28.0;
  static const double iconLG = 36.0;
  static const double iconXL = 48.0;
}
```

---

## 🧩 Widget Kustom (Reusable)

### 1. `CategoryCard` - Kartu Kategori (Home)
```dart
// lib/presentation/widgets/category_card.dart
class CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final bool isFocused;
  final VoidCallback onTap;
  final VoidCallback onFocusChange;
  
  // Focus animation: scale 1.05x, border kuning, shadow glow
  // Image: CachedNetworkImage dengan placeholder
  // Title: Text di bawah gambar, max 2 lines, ellipsis
}
```

### 2. `VideoCard` - Kartu Video (Category Detail)
```dart
// lib/presentation/widgets/video_card.dart
class VideoCard extends StatelessWidget {
  final VideoModel video;
  final bool isFocused;
  final VoidCallback onTap;
  final int index; // untuk numbering
  
  // Layout: Thumbnail (16:9) + Info panel di bawah
  // Badge: Episode number, HD badge, Duration
  // Focus: Border kuning + scale + shadow
}
```

### 3. `FocusableWidget` - Wrapper Focus TV
```dart
// lib/presentation/widgets/focusable_widget.dart
class FocusableWidget extends StatefulWidget {
  final Widget child;
  final FocusNode focusNode;
  final VoidCallback? onEnter;
  final VoidCallback? onFocusChange;
  final EdgeInsets focusPadding;
  
  // Handle: KeyEvent (D-pad), Focus highlight animation
}
```

### 4. `VideoPlayerWidget` - Custom Video Player
```dart
// lib/presentation/widgets/video_player_widget.dart
class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;
  final Function(Duration)? onPositionChanged;
  final VoidCallback? onCompleted;
  final VoidCallback? onError;
  
  // Wrapper video_player + chewie
  // Custom controls TV-friendly
  // Gesture: D-pad left/right = seek, up/down = volume
}
```

### 5. `LoadingShimmer` - Skeleton Loading
```dart
// lib/presentation/widgets/loading_shimmer.dart
// Shimmer effect untuk category card & video card
```

---

## 🔧 State Management

### Pilihan: **Riverpod** (Modern, Type-safe, Testable)

```dart
// lib/presentation/providers/video_provider.dart
// State: AsyncValue<List<CategoryModel>>

// Providers:
final videoRepositoryProvider = Provider<VideoRepository>((ref) => 
  VideoRepositoryImpl(LocalVideoDataSource())
);

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final repo = ref.watch(videoRepositoryProvider);
  return repo.getCategories();
});

final selectedCategoryProvider = StateProvider<CategoryModel?>((ref) => null);
final selectedVideoProvider = StateProvider<VideoModel?>((ref) => null);
final videoPlayerControllerProvider = StateProvider<VideoPlayerController?>((ref) => null);
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) => 
  SettingsNotifier()
);
```

---

## 📂 File JSON & Asset Structure

```
assets/
├── data/
│   └── videos.json           # Data utama video & kategori
├── images/
│   ├── categories/           # Thumbnail kategori (280x280)
│   │   ├── doraemon.jpg
│   │   ├── upin_ipin.jpg
│   │   ├── spongebob.jpg
│   │   ├── boboboiboy.jpg
│   │   ├── ejen_ali.jpg
│   │   ├── adit.jpg
│   │   ├── omar.jpg
│   │   └── hana.jpg
│   └── videos/               # Thumbnail video (320x180 - 16:9)
│       ├── doraemon_ep1.jpg
│       ├── doraemon_ep2.jpg
│       └── ...
├── icons/
│   ├── app_icon.png
│   ├── splash_logo.png
│   └── ...
└── fonts/
    └── (optional custom font)
```

---

## 🎮 Navigasi TV (D-Pad) - Critical

### Key Mapping
| Tombol Remote | Action |
|--------------|--------|
| **Atas** | Navigasi ke item atas / Volume Up (di player) |
| **Bawah** | Navigasi ke item bawah / Volume Down (di player) |
| **Kiri** | Navigasi ke item kiri / Seek Backward (di player) |
| **Kanan** | Navigasi ke item kanan / Seek Forward (di player) |
| **OK/Enter** | Pilih / Play-Pause (di player) |
| **Back** | Kembali / Exit Player / Keluar App |
| **Home** | Ke Home Screen Android TV |
| **Menu/Option** | Settings / More options |

### Focus Management Strategy
```dart
// lib/core/navigation/tv_focus_manager.dart
class TVFocusManager {
  // Grid navigation logic
  // Wrap-around (kanan paling → kiri paling)
  // Vertical/Horizontal grid navigation
  // Focus restoration saat back dari detail
}
```

---

## 📦 Dependencies (pubspec.yaml)

```yaml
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
  
  # TV Support
  android_tv: ^0.1.0  # optional, untuk detect TV

dev_dependencies:
  flutter_test:
    sdk: flutter
  riverpod_generator: ^2.3.0
  build_runner: ^2.4.0
  json_serializable: ^6.7.0
  very_good_analysis: ^5.1.0
```

---

## 🚀 Implementation Phases

### Phase 1: Foundation (Week 1)
- [ ] Setup Flutter project dengan Android TV support
- [ ] Setup Riverpod + GoRouter
- [ ] Create core theme (colors, text styles, dimensions)
- [ ] Create data models (Category, Video) + JSON serialization
- [ ] Create local JSON data source
- [ ] Create repository pattern

### Phase 2: Core UI (Week 2)
- [ ] Build Splash Screen
- [ ] Build Home Screen dengan Category Grid
- [ ] Create CategoryCard widget dengan focus animation
- [ ] Implement TV focus navigation (D-pad)
- [ ] Build Category Detail Screen dengan Video Grid
- [ ] Create VideoCard widget

### Phase 3: Video Player (Week 3)
- [ ] Integrate video_player + chewie
- [ ] Build Video Player Screen
- [ ] Custom TV-friendly controls
- [ ] D-pad controls untuk player (seek, volume)
- [ ] Auto-play next episode
- [ ] Landscape lock

### Phase 4: Polish & Features (Week 4)
- [ ] Settings Screen
- [ ] Parental lock (optional)
- [ ] Favorites/Watch later
- [ ] Continue watching
- [ ] Search (optional)
- [ ] Loading shimmers
- [ ] Error handling & empty states
- [ ] Performance optimization

### Phase 5: Testing & Release (Week 5)
- [ ] Test di device Android TV / STB
- [ ] Test remote navigation
- [ ] Test video playback (various formats)
- [ ] Memory/performance profiling
- [ ] Build release APK/AAB
- [ ] Documentation

---

## 📝 Catatan Penting

### Android TV Specific
```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<uses-feature android:name="android.software.leanback" android:required="true" />
<uses-feature android:name="android.hardware.touchscreen" android:required="false" />

<application
    android:banner="@drawable/tv_banner"  <!-- 320x180 px -->
    android:icon="@mipmap/ic_launcher"
    android:label="@string/app_name"
    android:theme="@style/Theme.Leanback">
    
    <activity
        android:name=".MainActivity"
        android:exported="true"
        android:launchMode="singleTop"
        android:theme="@style/Theme.Leanback"
        android:screenOrientation="landscape"
        android:configChanges="orientation|keyboardHidden|screenSize">
        <intent-filter>
            <action android:name="android.intent.action.MAIN" />
            <category android:name="android.intent.category.LEANBACK_LAUNCHER" />
        </intent-filter>
    </activity>
</application>
```

### Performance Tips
- Gunakan `ListView.builder` / `GridView.builder` untuk list panjang
- Cache images dengan `cached_network_image`
- Dispose VideoPlayerController dengan benar
- Gunakan `const` constructors dimana mungkin
- Avoid rebuild dengan `Consumer` / `ConsumerWidget` yang tepat

### Accessibility (Anak-anak)
- Font size minimal 18sp
- High contrast colors
- Voice over support (TalkBack)
- Simple language
- Large touch/focus targets (min 48dp)

---

## 📊 Success Metrics

| Metric | Target |
|--------|--------|
| App launch time | < 3 detik |
| Category grid scroll | 60 FPS |
| Video start time | < 2 detik |
| Memory usage | < 150 MB |
| APK size | < 50 MB |
| Crash-free rate | > 99.5% |

---

## 🔮 Future Enhancements (Post-MVP)

1. **Cloud Sync** - Sinkronisasi progress ke cloud
2. **Profiles** - Multi-user (Anak 1, Anak 2, Orang Tua)
3. **Download** - Offline viewing
4. **Chromecast** - Cast ke TV lain
5. **Parental Dashboard** - Kontrol waktu layar, riwayat tontonan
6. **Recommendations** - Berdasarkan riwayat
7. **Categories Filter** - Umur, Genre, Bahasa
8. **Subtitle Support** - Multi-bahasa subtitle

---

## 📁 File Checklist

```
✅ PLANNING.md (this file)
⬜ pubspec.yaml
⬜ lib/main.dart
⬜ lib/core/constants/app_colors.dart
⬜ lib/core/constants/app_dimensions.dart
⬜ lib/core/constants/app_strings.dart
⬜ lib/core/theme/app_theme.dart
⬜ lib/core/theme/app_text_styles.dart
⬜ lib/core/navigation/app_router.dart
⬜ lib/core/navigation/tv_focus_manager.dart
⬜ lib/data/models/category_model.dart
⬜ lib/data/models/video_model.dart
⬜ lib/data/datasources/local_video_data_source.dart
⬜ lib/data/repositories/video_repository_impl.dart
⬜ lib/domain/repositories/video_repository.dart
⬜ lib/domain/usecases/get_categories.dart
⬜ lib/domain/usecases/get_videos_by_category.dart
⬜ lib/presentation/providers/video_provider.dart
⬜ lib/presentation/providers/settings_provider.dart
⬜ lib/presentation/pages/splash_screen.dart
⬜ lib/presentation/pages/home_screen.dart
⬜ lib/presentation/pages/category_detail_screen.dart
⬜ lib/presentation/pages/video_player_screen.dart
⬜ lib/presentation/pages/settings_screen.dart
⬜ lib/presentation/widgets/category_card.dart
⬜ lib/presentation/widgets/video_card.dart
⬜ lib/presentation/widgets/focusable_widget.dart
⬜ lib/presentation/widgets/video_player_widget.dart
⬜ lib/presentation/widgets/loading_shimmer.dart
⬜ lib/presentation/widgets/custom_app_bar.dart
⬜ assets/data/videos.json
⬜ assets/images/categories/*.jpg
⬜ assets/images/videos/*.jpg
⬜ android/app/src/main/AndroidManifest.xml
⬜ android/app/src/main/res/drawable/tv_banner.png
```

---

*Dokumen ini akan diupdate seiring berjalannya development. Last updated: 2025*