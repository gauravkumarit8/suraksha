/// Normalises a user-typed mobile number to E.164 (e.g. +919876543210).
/// Returns null when the number is not acceptable.
///
/// Accepted: 10-digit Indian mobiles (start 6-9), optional leading 0 or 91,
/// and any international number written as +<8-15 digits>.
String? normalizePhone(String input) {
  final cleaned = input.replaceAll(RegExp(r'[\s\-().]'), '');
  if (cleaned.isEmpty) return null;

  if (cleaned.startsWith('+')) {
    final digits = cleaned.substring(1);
    if (!RegExp(r'^\d{8,15}$').hasMatch(digits)) return null;
    // Indian numbers must be well formed.
    if (digits.startsWith('91') &&
        !RegExp(r'^91[6-9]\d{9}$').hasMatch(digits)) {
      return null;
    }
    return '+$digits';
  }

  if (RegExp(r'^[6-9]\d{9}$').hasMatch(cleaned)) return '+91$cleaned';
  if (RegExp(r'^0[6-9]\d{9}$').hasMatch(cleaned)) {
    return '+91${cleaned.substring(1)}';
  }
  if (RegExp(r'^91[6-9]\d{9}$').hasMatch(cleaned)) return '+$cleaned';
  return null;
}
