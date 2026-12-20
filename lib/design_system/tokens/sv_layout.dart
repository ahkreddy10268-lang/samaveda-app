/// Spacing scale — Figma "Saamaveda Design Tokens" › spacing.
abstract final class SvSpace {
  static const double s0 = 0;
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
  static const double s64 = 64;

  /// Side gutter of every screen (402 px frame, 370 px content).
  static const double screen = s16;
}

/// Radius scale — Figma "Saamaveda Design Tokens" › radius.
abstract final class SvRadius {
  static const double none = 0;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double x2l = 24;
  static const double full = 999;
}

/// Minimum interactive size. Figma draws 44 (iOS); Android's tap-target
/// guideline is 48, and accessibility wins over Figma (batch 6).
abstract final class SvTarget {
  static const double min = 48;
}

/// Layout limits that are not Figma variables.
abstract final class SvLayout {
  /// Widest a content column grows on tablets and landscape (402 px frames
  /// are the design target).
  static const double contentMaxWidth = 600;
}
