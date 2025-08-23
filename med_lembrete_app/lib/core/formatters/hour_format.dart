import 'package:flutter/services.dart';

class HorarioInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String texto = newValue.text.replaceAll(':', '');

    if (texto.length > 4) texto = texto.substring(0, 4);

    String resultado = '';
    for (int i = 0; i < texto.length; i++) {
      if (i == 2) resultado += ':';
      resultado += texto[i];
    }

    return TextEditingValue(
      text: resultado,
      selection: TextSelection.collapsed(offset: resultado.length),
    );
  }
}
