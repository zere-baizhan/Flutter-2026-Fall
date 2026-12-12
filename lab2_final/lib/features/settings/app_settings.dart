enum AppTheme { system, light, dark }

const wards = ['Therapy', 'Surgery', 'Cardiology', 'Pediatrics'];

class AppSettings {
  const AppSettings({
    this.theme = AppTheme.system,
    this.ward = 'Therapy',
    this.plannedOnly = false,
    this.welcomed = false,
  });

  final AppTheme theme;
  final String ward;

  /// My round opens with the "planned" filter on.
  final bool plannedOnly;

  /// The welcome screen has been seen.
  final bool welcomed;

  AppSettings copyWith({
    AppTheme? theme,
    String? ward,
    bool? plannedOnly,
    bool? welcomed,
  }) => AppSettings(
    theme: theme ?? this.theme,
    ward: ward ?? this.ward,
    plannedOnly: plannedOnly ?? this.plannedOnly,
    welcomed: welcomed ?? this.welcomed,
  );
}
