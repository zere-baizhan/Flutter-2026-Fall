class Drug {
  const Drug({
    required this.id,
    required this.brandName,
    required this.genericName,
    this.manufacturer,
    this.purpose,
    this.warnings,
    this.dosage,
  });
  final String id;
  final String brandName;
  final String genericName;
  final String? manufacturer;
  final String? purpose;
  final String? warnings;
  final String? dosage;

  /// openFDA keeps names inside `openfda`, and every text field is a list.
  /// `set_id` stays the same when a label is updated; `id` does not, and a
  /// task saved with it would point at nothing after the next update.
  factory Drug.fromJson(Map<String, dynamic> json) {
    final openfda = json['openfda'] as Map<String, dynamic>? ?? const {};
    return Drug(
      id: (json['set_id'] ?? json['id']) as String,
      brandName:
          _first(openfda['brand_name']) ??
          (throw const FormatException('no brand_name')),
      genericName:
          _first(openfda['generic_name']) ??
          (throw const FormatException('no generic_name')),
      manufacturer: _first(openfda['manufacturer_name']),
      purpose: _first(json['purpose']) ?? _first(json['indications_and_usage']),
      warnings: _warnings(json),
      dosage: _first(json['dosage_and_administration']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'openfda': {
      'brand_name': [brandName],
      'generic_name': [genericName],
      if (manufacturer != null) 'manufacturer_name': [manufacturer],
    },
    if (purpose != null) 'purpose': [purpose],
    if (warnings != null) 'warnings': [warnings],
    if (dosage != null) 'dosage_and_administration': [dosage],
  };

  /// Prescription labels have no `warnings`: theirs are in `boxed_warning`
  /// (the most serious, shown first) and `warnings_and_cautions`.
  static String? _warnings(Map<String, dynamic> json) {
    final parts = [
      ?_first(json['boxed_warning']),
      ?(_first(json['warnings']) ?? _first(json['warnings_and_cautions'])),
    ];
    return parts.isEmpty ? null : parts.join('\n\n');
  }

  static String? _first(Object? value) =>
      value is List && value.isNotEmpty ? value.first as String : null;
}
