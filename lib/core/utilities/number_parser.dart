/// Parses user input, accepting Persian (۰-۹) and Arabic-Indic (٠-٩) digits,
/// Arabic decimal/thousand separators, and "," as decimal when no "." is present.
double? parseLocalizedNumber(String input) {
  final b = StringBuffer();
  for (final r in input.trim().runes) {
    if (r >= 0x06F0 && r <= 0x06F9) {
      b.writeCharCode(r - 0x06F0 + 0x30);
    } else if (r >= 0x0660 && r <= 0x0669) {
      b.writeCharCode(r - 0x0660 + 0x30);
    } else if (r == 0x066B) {
      b.write('.'); // Arabic decimal separator
    } else if (r == 0x066C || r == 0x060C || r == 0x20 || r == 0xA0) {
      // thousands separators / spaces
    } else {
      b.writeCharCode(r);
    }
  }
  var s = b.toString();
  if (s.isEmpty) return null;
  s = s.contains('.') ? s.replaceAll(',', '') : s.replaceAll(',', '.');
  final v = double.tryParse(s);
  return (v == null || !v.isFinite) ? null : v;
}
