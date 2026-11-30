import 'package:flutter/services.dart';
import 'package:characters/characters.dart';

class UnicodeCodePointLengthFormatter extends TextInputFormatter {
  const UnicodeCodePointLengthFormatter(this.maxCodePoints);

  final int maxCodePoints;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.runes.length <= maxCodePoints) return newValue;

    final buffer = StringBuffer();
    var codePointCount = 0;
    for (final grapheme in newValue.text.characters) {
      final nextCount = codePointCount + grapheme.runes.length;
      if (nextCount > maxCodePoints) break;
      buffer.write(grapheme);
      codePointCount = nextCount;
    }
    final text = buffer.toString();
    int clampOffset(int offset) {
      if (offset < 0) return offset;
      final utf16Offset = offset.clamp(0, newValue.text.length);
      final prefix = newValue.text
          .substring(0, utf16Offset)
          .characters
          .toList(growable: false);
      final prefixText = StringBuffer();
      var prefixCount = 0;
      for (final grapheme in prefix) {
        final nextCount = prefixCount + grapheme.runes.length;
        if (nextCount > maxCodePoints) break;
        prefixText.write(grapheme);
        prefixCount = nextCount;
      }
      return prefixText.length;
    }

    return newValue.copyWith(
      text: text,
      selection: TextSelection(
        baseOffset: clampOffset(newValue.selection.baseOffset),
        extentOffset: clampOffset(newValue.selection.extentOffset),
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
      composing: TextRange.empty,
    );
  }
}
