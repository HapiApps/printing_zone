import 'package:flutter/services.dart';

class InputFormatters {
  static List<TextInputFormatter> mobileNumberInput = [
    LengthLimitingTextInputFormatter(10),
    FilteringTextInputFormatter.digitsOnly,
    FilteringTextInputFormatter.allow(RegExp("[0-9]"))
  ];
  static List<TextInputFormatter> passwordInput = [
    LengthLimitingTextInputFormatter(16)
  ];
  static List<TextInputFormatter> quantityInput = [
    LengthLimitingTextInputFormatter(3),
    FilteringTextInputFormatter.digitsOnly,
    FilteringTextInputFormatter.allow(RegExp("[0-9]"))
  ];

  static List<TextInputFormatter> variationInput = [
    LengthLimitingTextInputFormatter(3),
    FilteringTextInputFormatter.allow(RegExp("[0-9 .]"))
    //FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
  ];

  static List<TextInputFormatter> pinCodeInput = [
    LengthLimitingTextInputFormatter(6),
    FilteringTextInputFormatter.allow(RegExp("[0-9]"))
  ];

  static List<TextInputFormatter> gstInputFormat = [
    LengthLimitingTextInputFormatter(15),
    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
    TextInputFormatter.withFunction((oldValue, newValue) {
      return newValue.copyWith(
        text: newValue.text.toUpperCase(),
        selection: newValue.selection,
      );
    }),
  ];

  static List<TextInputFormatter> textOnlyInput = [
    FilteringTextInputFormatter.allow(
        RegExp("[a-zA-Z ]")), // allows letters and space
  ];
}
