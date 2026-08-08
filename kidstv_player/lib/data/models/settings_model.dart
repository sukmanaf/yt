class SettingsModel {
  final String defaultQuality; // 'auto', '720p', '480p'
  final bool autoPlayNext;
  final String language; // 'id', 'en'
  final bool parentalLock;

  const SettingsModel({
    this.defaultQuality = 'auto',
    this.autoPlayNext = true,
    this.language = 'id',
    this.parentalLock = false,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      defaultQuality: json['defaultQuality'] as String? ?? 'auto',
      autoPlayNext: json['autoPlayNext'] as bool? ?? true,
      language: json['language'] as String? ?? 'id',
      parentalLock: json['parentalLock'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'defaultQuality': defaultQuality,
      'autoPlayNext': autoPlayNext,
      'language': language,
      'parentalLock': parentalLock,
    };
  }

  SettingsModel copyWith({
    String? defaultQuality,
    bool? autoPlayNext,
    String? language,
    bool? parentalLock,
  }) {
    return SettingsModel(
      defaultQuality: defaultQuality ?? this.defaultQuality,
      autoPlayNext: autoPlayNext ?? this.autoPlayNext,
      language: language ?? this.language,
      parentalLock: parentalLock ?? this.parentalLock,
    );
  }

  /// Default settings saat pertama kali install
  static const SettingsModel defaults = SettingsModel();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModel &&
          runtimeType == other.runtimeType &&
          defaultQuality == other.defaultQuality &&
          autoPlayNext == other.autoPlayNext &&
          language == other.language &&
          parentalLock == other.parentalLock;

  @override
  int get hashCode =>
      defaultQuality.hashCode ^
      autoPlayNext.hashCode ^
      language.hashCode ^
      parentalLock.hashCode;

  @override
  String toString() =>
      'SettingsModel(quality: $defaultQuality, autoPlay: $autoPlayNext, lang: $language)';
}
