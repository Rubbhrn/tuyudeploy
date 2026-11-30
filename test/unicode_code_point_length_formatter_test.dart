import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/ui/unicode_code_point_length_formatter.dart';

void main() {
  const formatter = UnicodeCodePointLengthFormatter(300);

  test('keeps exactly 300 accented and combining code points', () {
    final text = 'á' * 300;
    final result = formatter.formatEditUpdate(
      const TextEditingValue(),
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    expect(result.text, text);
    expect(result.text.runes.length, 300);
  });

  test('truncates 301 code points without splitting a surrogate pair', () {
    final text = '🙂' * 301;
    final result = formatter.formatEditUpdate(
      const TextEditingValue(),
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    expect(result.text, '🙂' * 300);
    expect(result.text.runes.length, 300);
    expect(result.selection.extentOffset, result.text.length);
  });

  test('counts whole emoji sequences by their Unicode code points', () {
    const family = '👨‍👩‍👧‍👦';
    final text = family * 43;
    final result = formatter.formatEditUpdate(
      const TextEditingValue(),
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    expect(result.text.runes.length, 294);
    expect(result.text, family * 42);
  });

  test('counts a combining accent as two code points', () {
    final composedAsTwoCodePoints = 'e\u0301' * 151;
    final result = formatter.formatEditUpdate(
      const TextEditingValue(),
      TextEditingValue(text: composedAsTwoCodePoints),
    );
    expect(result.text.runes.length, 300);
    expect(result.text, 'e\u0301' * 150);
  });
}
