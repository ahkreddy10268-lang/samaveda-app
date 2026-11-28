import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Applies the original Guest Experience theme (D73) to Guest screens only.
class GuestTheme extends StatelessWidget {
  const GuestTheme({super.key, required this.child});

  final Widget child;

  static final ThemeData _theme = AppTheme.guest();

  @override
  Widget build(BuildContext context) => Theme(
    data: _theme,
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.guestBars,
      child: child,
    ),
  );
}

/// A page route for Guest pages: routes pushed on the app navigator do not
/// inherit the theme of the page that pushed them, so each gets it here.
Route<T> guestRoute<T>({required WidgetBuilder builder}) =>
    MaterialPageRoute<T>(
      builder: (BuildContext context) => GuestTheme(child: builder(context)),
    );
