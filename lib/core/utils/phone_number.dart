/// What a customer types into the phone field, turned into the national
/// number Firebase needs after the country code.
///
/// People type numbers the way they dial them at home: with the national
/// trunk prefix ("0300 1234567" in Pakistan, "07700 900123" in the UK), with
/// the country code again ("+92 300…", "0092 300…"), with spaces, dashes or
/// Arabic-Indic digits. Sending "+92" + "03001234567" makes Firebase reject
/// the number or text a stranger, so all of that is stripped here.
class PhoneNumberInput {
  const PhoneNumberInput._();

  /// Countries whose national numbers keep their leading 0 after the country
  /// code (Italy, San Marino, Vatican) — the 0 is part of the number there.
  static const _keepsLeadingZero = {'39', '378', '379'};

  /// National significant number: digits only, without the country code and
  /// without the trunk prefix.
  static String nationalDigits(
    String input, {
    required String dialCode,
    int? expectedDigits,
  }) {
    final code = dialCode.replaceAll(RegExp(r'\D'), '');
    var digits = _asciiDigits(input).replaceAll(RegExp(r'\D'), '');
    final international = input.trimLeft().startsWith('+') ||
        digits.startsWith('00') && digits.length > 10;

    if (international) {
      digits = digits.replaceFirst(RegExp(r'^00'), '');
      if (code.isNotEmpty && digits.startsWith(code)) {
        digits = digits.substring(code.length);
      }
    } else if (code.isNotEmpty &&
        expectedDigits != null &&
        digits.length == expectedDigits + code.length &&
        digits.startsWith(code)) {
      // "923001234567" pasted without the plus.
      digits = digits.substring(code.length);
    }

    if (!_keepsLeadingZero.contains(code)) {
      digits = digits.replaceFirst(RegExp(r'^0+'), '');
    }
    return digits;
  }

  /// [expectedDigits] is the market's exact national length (bootstrap
  /// `market.phone.digits`) and only applies when the picked country is the
  /// market's own country.
  static bool isValid(
    String nationalDigits, {
    required String dialCode,
    int? expectedDigits,
  }) {
    final length = nationalDigits.length;
    if (length == 0) return false;
    if (expectedDigits != null && expectedDigits > 0) {
      return length == expectedDigits;
    }
    // North America: always area code + 7 digits.
    if (dialCode.replaceAll(RegExp(r'\D'), '') == '1') return length == 10;
    // E.164 caps the whole number at 15 digits including the country code.
    final code = dialCode.replaceAll(RegExp(r'\D'), '');
    return length >= 6 && length + code.length <= 15;
  }

  /// "+92" + "3001234567".
  static String e164(String nationalDigits, {required String dialCode}) =>
      '+${dialCode.replaceAll(RegExp(r'\D'), '')}$nationalDigits';

  /// ٠١٢٣٤٥٦٧٨٩ (Arabic-Indic) and ۰۱۲۳۴۵۶۷۸۹ (Persian/Urdu) → 0-9.
  static String _asciiDigits(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(0x30 + rune - 0x0660);
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(0x30 + rune - 0x06F0);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }
}
