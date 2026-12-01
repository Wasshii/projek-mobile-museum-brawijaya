import 'package:flutter/services.dart';

/// Jumlah tiket tidak boleh 0: jika user mengetik 0 maka otomatis jadi 1.
/// Angka 0 di depan juga dihapus ("05" → "5"). Angka seperti "10" tetap boleh.
class MinOneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final t = newValue.text;
    if (t.isEmpty) return newValue;
    final stripped = t.replaceFirst(RegExp(r'^0+'), '');
    final out = stripped.isEmpty ? '1' : stripped;
    if (out == t) return newValue;
    return TextEditingValue(text: out, selection: TextSelection.collapsed(offset: out.length));
  }
}
