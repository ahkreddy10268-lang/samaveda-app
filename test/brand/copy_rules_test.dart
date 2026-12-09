import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Copy and brand rules over every string literal in `lib/` (comments are
/// ignored). Each rule lists file:line for every hit.
void main() {
  final Map<String, List<String>> literals = _stringLiterals();

  List<String> hits(RegExp rx) => <String>[
    for (final MapEntry<String, List<String>> e in literals.entries)
      for (final String s in e.value)
        if (rx.hasMatch(s)) '${e.key}: $s',
  ];

  test('courses are Vocal, Violin and Keyboard only', () {
    expect(
      hits(
        RegExp(
          r'\b(mridangam|veena|tabla|flute|guitar|sitar|ghatam|harmonium)\b',
          caseSensitive: false,
        ),
      ),
      isEmpty,
    );
  });
}

/// file:line → string literals on that line (single or double quoted).
Map<String, List<String>> _stringLiterals() {
  final RegExp lit = RegExp(
    r"'(?:[^'\\]|\\.)*'"
    '|'
    r'"(?:[^"\\]|\\.)*"',
  );
  final Map<String, List<String>> out = <String, List<String>>{};
  for (final FileSystemEntity f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    final List<String> lines = f.readAsLinesSync();
    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i].trimLeft();
      if (line.startsWith('//') || line.startsWith('import ')) continue;
      final List<String> found = <String>[
        for (final Match m in lit.allMatches(lines[i])) m.group(0)!,
      ];
      if (found.isNotEmpty) out['${f.path}:${i + 1}'] = found;
    }
  }
  return out;
}
