import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/entry/entry.dart';

import 'entry_flow_test.dart' show Harness;

/// Entry & sign-in screens at the Figma frame size (402 × 874) in both
/// themes, with the real fonts, for side-by-side review against Figma.
Future<void> _loadFonts() async {
  // Lucide glyphs (the Welcome speaker button) instead of empty boxes.
  await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
        rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
      ))
      .load();
  for (final (String family, List<String> files) in <(String, List<String>)>[
    (
      'CormorantGaramond',
      <String>['CormorantGaramond-SemiBold', 'CormorantGaramond-Bold'],
    ),
    (
      'Manrope',
      <String>[
        'Manrope-Regular',
        'Manrope-Medium',
        'Manrope-SemiBold',
        'Manrope-Bold',
      ],
    ),
  ]) {
    final FontLoader l = FontLoader(family);
    for (final String f in files) {
      l.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await l.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  final Map<String, Widget> screens = <String, Widget>{
    'welcome': const WelcomeScreen(),
    'choose_sign_in': const ChooseRoleScreen(mode: RoleMode.signIn),
    'activate_parent': const ActivateParentScreen(),
    'student_access': const StudentAccessScreen(),
    'phone': const PhoneSignInScreen(),
    'code': const VerifyCodeScreen(mobileNumber: '9800000101'),
    'staff': const StaffSignInScreen(),
    'not_linked': AccountStateScreen(
      state: AccountState.notLinked,
      mobileNumber: '9811111111',
      onPrimary: () {},
    ),
  };

  for (final ThemeMode mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    for (final MapEntry<String, Widget> e in screens.entries) {
      testWidgets('${e.key} ${mode.name}', (WidgetTester t) async {
        t.view.physicalSize = const Size(402 * 2, 874 * 2);
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        await t.pumpWidget(Harness().app(home: e.value, mode: mode));
        await t.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${e.key}_${mode.name}.png'),
        );
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 61));
      });
    }
  }
}
