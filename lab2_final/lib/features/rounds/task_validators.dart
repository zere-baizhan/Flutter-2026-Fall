/// Plain functions, so the rules are tested without a screen.
String? validateRequired(String? value, String message) =>
    (value ?? '').trim().isEmpty ? message : null;

/// "500 mg", "5 000 IU", "2 tablets": an amount above zero, then a unit.
String? validateDose(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter the dose';
  final match = RegExp(
    r'^(\d[\d ]*(?:[.,]\d+)?)\s*(\p{L}.*)$',
    unicode: true,
  ).firstMatch(text);
  if (match == null) return 'Amount and unit, for example "500 mg"';
  final number = (match.group(1) ?? '').replaceAll(' ', '');
  final amount = double.tryParse(number.replaceAll(',', '.')) ?? 0;
  return amount > 0 ? null : 'The amount must be above zero';
}
