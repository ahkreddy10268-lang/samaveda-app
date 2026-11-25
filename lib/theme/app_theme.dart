import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';

/// Legacy colour names used by the placeholder guest tabs, now pointing at the
/// design-system palette. The app theme itself is `core/theme/app_theme.dart`.
abstract final class AppColors {
  static const Color ivory = AppPalette.sand100;
  static const Color maroon = AppPalette.maroon500;
}
