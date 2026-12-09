import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Hard-coded design values outside `lib/design_system/` (comments skipped).
///
/// `test/fixtures/design_lint_baseline.json` holds today's counts per file
/// and rule. More hits than the baseline fails with file:line; fewer fails
/// too, so the baseline is shrunk in the same commit as the fix. Regenerate:
///   UPDATE_DESIGN_LINT=1 flutter test test/design_system/design_lint_test.dart
const Map<String, String> rules = <String, String>{
  'color-literal': r'Color\(0x',
  'colors': r'\bColors\.(?!transparent\b)',
  'text-style': r'\bTextStyle\(',
  'font-size': r'\bfontSize:',
  'font-weight': r'\bFontWeight\.',
  'radius-number': r'BorderRadius\.circular\(\s*[\d.]+\s*\)',
  'insets-number': r'EdgeInsets\.\w+\((\s*\d|[^)]*[:,]\s*\d)',
  'gap-number': r'SizedBox\(\s*(height|width):\s*[\d.]+\s*[,)]',
  'duration-number': r'Duration\(\s*milliseconds:\s*\d+',
  'box-shadow': r'\bBoxShadow\(',
  'material-button': r'\b(Elevated|Text|Outlined|Filled)Button\b',
  'raw-toggle': r'(?<![\w.])(Switch|Checkbox)\(',
};

const String baselinePath = 'test/fixtures/design_lint_baseline.json';

void main() {
  test('design lint: no new hard-coded values; baseline only shrinks', () {
    final Map<String, Map<String, List<int>>> hits = scan();
    final Map<String, Map<String, int>> now = <String, Map<String, int>>{
      for (final MapEntry<String, Map<String, List<int>>> f in hits.entries)
        f.key: <String, int>{
          for (final MapEntry<String, List<int>> r in f.value.entries)
            r.key: r.value.length,
        },
    };
    if (Platform.environment['UPDATE_DESIGN_LINT'] == '1') {
      final List<String> files = now.keys.toList()..sort();
      File(baselinePath).writeAsStringSync(
        '${const JsonEncoder.withIndent(' ').convert(<String, Object>{for (final String f in files) f: now[f]!})}\n',
      );
    }
    final Map<String, dynamic> base = jsonDecode(
      File(baselinePath).readAsStringSync(),
    ) as Map<String, dynamic>;
    final List<String> grew = <String>[];
    final List<String> shrank = <String>[];
    final Set<String> files = <String>{...now.keys, ...base.keys};
    for (final String f in files) {
      final Map<String, dynamic> b =
          (base[f] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final Map<String, int> n = now[f] ?? <String, int>{};
      for (final String r in <String>{...b.keys, ...n.keys}) {
        final int was = (b[r] as int?) ?? 0;
        final int is_ = n[r] ?? 0;
        if (is_ > was) {
          grew.add('$f [$r] $was → $is_ at lines ${hits[f]![r]!.join(', ')}');
        } else if (is_ < was) {
          shrank.add('$f [$r] $was → $is_');
        }
      }
    }
    expect(grew, isEmpty, reason: 'New hard-coded values; use Sv tokens.');
    expect(
      shrank,
      isEmpty,
      reason: 'Fixed: shrink the baseline (UPDATE_DESIGN_LINT=1).',
    );
  });

  test('every rule detects its pattern', () {
    const Map<String, String> samples = <String, String>{
      'color-literal': 'Color(0xFF000000)',
      'colors': 'Colors.red',
      'text-style': 'TextStyle(height: 1)',
      'font-size': 'fontSize: 12',
      'font-weight': 'FontWeight.w600',
      'radius-number': 'BorderRadius.circular(12)',
      'insets-number': 'EdgeInsets.all(16)',
      'gap-number': 'SizedBox(height: 8)',
      'duration-number': 'Duration(milliseconds: 200)',
      'box-shadow': 'BoxShadow(blurRadius: 4)',
      'material-button': 'FilledButton(',
      'raw-toggle': 'Switch(value: true)',
    };
    for (final MapEntry<String, String> r in rules.entries) {
      expect(RegExp(r.value).hasMatch(samples[r.key]!), isTrue, reason: r.key);
    }
    expect(RegExp(rules['colors']!).hasMatch('Colors.transparent'), isFalse);
    expect(
      RegExp(rules['gap-number']!).hasMatch('SizedBox(height: SvSpace.s8)'),
      isFalse,
    );
    expect(RegExp(rules['raw-toggle']!).hasMatch('SvSwitch('), isFalse);
    expect(
      RegExp(rules['insets-number']!).hasMatch('EdgeInsets.only(left: 4)'),
      isTrue,
    );
    expect(
      RegExp(rules['insets-number']!)
          .hasMatch('EdgeInsets.symmetric(horizontal: SvSpace.s16)'),
      isFalse,
    );
  });
}

/// file → rule → line numbers.
Map<String, Map<String, List<int>>> scan() {
  final Map<String, RegExp> rx = <String, RegExp>{
    for (final MapEntry<String, String> r in rules.entries)
      r.key: RegExp(r.value),
  };
  final Map<String, Map<String, List<int>>> out =
      <String, Map<String, List<int>>>{};
  final List<File> files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (File f) =>
            f.path.endsWith('.dart') &&
            !f.path.startsWith('lib/design_system/'),
      )
      .toList();
  for (final File f in files) {
    final List<String> lines = f.readAsLinesSync();
    for (int i = 0; i < lines.length; i++) {
      final String code = lines[i].split('//').first;
      for (final MapEntry<String, RegExp> r in rx.entries) {
        final int n = r.value.allMatches(code).length;
        for (int k = 0; k < n; k++) {
          out
              .putIfAbsent(f.path, () => <String, List<int>>{})
              .putIfAbsent(r.key, () => <int>[])
              .add(i + 1);
        }
      }
    }
  }
  return out;
}
