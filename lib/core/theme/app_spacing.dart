/// Spacing scale extracted from the Figma component library. Prefer these
/// constants over magic numbers so paddings/gaps stay consistent with the
/// design across every screen.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Standard horizontal screen margin (`px-[16px]` in the Figma frames).
  static const double screenPadding = lg;

  // Component-specific fixed sizes (kept here so widgets share one value).
  static const double controlHeight = 48; // buttons, inputs, stepper
  static const double topBarHeight = 64; // home-style top app bar
  static const double topBarBackEnabledHeight = 48;
  /// Back chevron / arrow in [AppBackTopBar] and other nav headers.
  static const double backIconSize = 28;
  static const double bottomNavHeight = 72;
  static const double fabSize = 56;
  static const double avatarSm = 48;
}
