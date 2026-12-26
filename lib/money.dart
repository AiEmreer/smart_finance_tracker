/// Parse Turkish-formatted currency, also accepting a dot as decimal separator.
/// Reject non-finite, negative, malformed and overly precise amounts.
double? parseMoney(String input, {bool allowZero = false}) {
  var value = input.trim().replaceAll(RegExp(r'\s+'), '');
  if (RegExp(r'^\d{1,3}(\.\d{3})+(,\d{1,2})?$').hasMatch(value)) {
    value = value.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(,\d{3})+(\.\d{1,2})?$').hasMatch(value)) {
    value = value.replaceAll(',', '');
  } else if (RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(value)) {
    value = value.replaceAll(',', '.');
  } else {
    return null;
  }
  final amount = double.tryParse(value);
  if (amount == null ||
      !amount.isFinite ||
      amount < 0 ||
      (!allowZero && amount == 0) ||
      amount > 999999999999) {
    return null;
  }
  return amount;
}

/// Prefer a number explicitly associated with currency. If several amounts
/// or several unqualified numbers occur, ask the user instead of guessing.
double? extractVoiceAmount(String text) {
  final explicit = RegExp(
    r'(?:₺\s*([\d.,]+)|([\d.,]+)\s*(?:tl\b|lira\b|₺))',
    caseSensitive: false,
  ).allMatches(text).toList();
  if (explicit.length == 1) {
    return parseMoney(explicit.single.group(1) ?? explicit.single.group(2)!);
  }
  if (explicit.isNotEmpty) return null;
  final numeric = RegExp(r'\d+(?:[.,]\d+)*').allMatches(text).toList();
  return numeric.length == 1 ? parseMoney(numeric.single.group(0)!) : null;
}
