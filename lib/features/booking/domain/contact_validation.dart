/// Validation for the booking details form. Returns an error message, or
/// null when the value is acceptable. Mirrors the server's checks.
abstract final class ContactValidation {
  static final RegExp _name = RegExp(r"^[\p{L} .'-]+$", unicode: true);
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? name(String? value, {required String field}) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter $field';
    if (v.length < 2) return 'Enter at least 2 letters';
    if (v.length > 60) return 'Use 60 characters or fewer';
    if (!_name.hasMatch(v)) return 'Use letters only';
    return null;
  }

  /// Age in whole years, 3 to 99.
  static String? age(String? value) {
    final int? a = int.tryParse((value ?? '').trim());
    return a == null || a < 3 || a > 99 ? 'Enter an age from 3 to 99' : null;
  }

  /// Optional; checked only when filled in.
  static String? email(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return null;
    return v.length <= 120 && _email.hasMatch(v)
        ? null
        : 'Enter a valid email address';
  }

  /// A mobile number for [dialCode]: 10 digits starting 6–9 for India,
  /// otherwise 6 to 14 digits.
  static String? mobile(String? value, {String dialCode = '+91'}) =>
      normaliseMobile(value, dialCode: dialCode) == null
      ? (dialCode == '+91'
            ? 'Enter a valid 10-digit mobile number'
            : 'Enter a valid mobile number')
      : null;

  /// The bare digits, or null when [value] is not a valid mobile number.
  static String? normaliseMobile(String? value, {String dialCode = '+91'}) {
    String digits = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (digits.startsWith(dialCode)) digits = digits.substring(dialCode.length);
    if (dialCode != '+91') {
      return RegExp(r'^\d{6,14}$').hasMatch(digits) ? digits : null;
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digits) ? digits : null;
  }
}
