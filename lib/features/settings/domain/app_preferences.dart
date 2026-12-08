enum AppLanguage { arabic, english }

enum AppAppearance { system, light, dark }

class AppPreferences {
  const AppPreferences({
    this.language = AppLanguage.arabic,
    this.appearance = AppAppearance.system,
    this.onboardingComplete = false,
  });
  final AppLanguage language;
  final AppAppearance appearance;
  final bool onboardingComplete;

  AppPreferences copyWith({
    AppLanguage? language,
    AppAppearance? appearance,
    bool? onboardingComplete,
  }) => AppPreferences(
    language: language ?? this.language,
    appearance: appearance ?? this.appearance,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
  );

  Map<String, Object?> toJson() => {
    'language': language.name,
    'appearance': appearance.name,
    'onboardingComplete': onboardingComplete,
  };

  factory AppPreferences.fromJson(Map<String, Object?> json) => AppPreferences(
    language: AppLanguage.values.firstWhere(
      (value) => value.name == json['language'],
      orElse: () => AppLanguage.arabic,
    ),
    appearance: AppAppearance.values.firstWhere(
      (value) => value.name == json['appearance'],
      orElse: () => AppAppearance.system,
    ),
    onboardingComplete: json['onboardingComplete'] == true,
  );
}

abstract interface class PreferencesRepository {
  Future<AppPreferences> load();
  Future<void> save(AppPreferences preferences);
}
