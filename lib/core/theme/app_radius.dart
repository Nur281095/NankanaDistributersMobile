import 'package:flutter/material.dart';

/// Corner radius tokens. `pill` is used for badges/progress tracks/FAB and
/// anything that should render as a fully rounded stadium shape.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double pill = 9999;

  static const BorderRadius xsRadius = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius pillRadius =
      BorderRadius.all(Radius.circular(pill));
}
