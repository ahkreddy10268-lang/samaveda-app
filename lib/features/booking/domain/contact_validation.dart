/// Validation for the booking contact form. Returns an error message, or
/// null when the value is acceptable.
abstract final class ContactValidation {
  static final RegExp _name = RegExp(r"^[\p{L} .'-]+$", unicode: true);

  static String? name(String? value, {required String field}) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter $field';
    if (v.length < 2) return 'Enter at least 2 letters';
    if (v.length > 60) return 'Use 60 characters or fewer';
    if (!_name.hasMatch(v)) return 'Use letters only';
    return null;
  }

  /// A 10-digit Indian mobile number (starts 6–9), with an optional +91 or
  /// 0 prefix and spaces or dashes.
  static String? mobile(String? value) => normaliseMobile(value) == null
      ? 'Enter a valid 10-digit mobile number'
      : null;

  /// The bare 10 digits, or null when [value] is not a valid mobile number.
  static String? normaliseMobile(String? value) {
    String digits = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (digits.startsWith('+91')) {
      digits = digits.substring(3);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digits) ? digits : null;
  }
}
