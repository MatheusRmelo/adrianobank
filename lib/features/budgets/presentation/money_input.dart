import 'package:flutter/services.dart';

import '../../../core/format/formatters.dart';
import '../../../core/money/money.dart';

/// Digitação em centavos: cada dígito entra pela direita.
class MoneyInputFormatter extends TextInputFormatter {
  const MoneyInputFormatter(this._formatters);

  static const _maxDigits = 11;

  final Formatters _formatters;

  static Money parse(String text) {
    final digits = text.replaceAll(RegExp(r'\D'), '');
    return Money(digits.isEmpty ? 0 : int.parse(digits));
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > _maxDigits) return oldValue;
    final text = _formatters.money(parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
