import 'package:flutter/widgets.dart';

/// iOS dark, as the system ships it.
///
/// The app used to carry a warm-black darkroom palette invented for it. This
/// one is the system palette instead, because the point of the pass is that
/// the app reads like a first-party photo tool: pure black behind the
/// picture, one grey for the sheet, one lighter grey for the cells inside it,
/// and hairlines that are actually half a point.
abstract final class Spk {
  // Surfaces, darkest to lightest.
  static const Color background = Color(0xFF000000);
  static const Color sheet = Color(0xFF1C1C1E);
  static const Color cell = Color(0xFF2C2C2E);
  static const Color cellHighlighted = Color(0xFF3A3A3C);
  static const Color separator = Color(0xFF3A3A3C);
  static const Color sliderTrack = Color(0xFF48484A);

  // Labels. iOS states these as white at three opacities over black.
  static const Color label = Color(0xFFFFFFFF);
  static const Color secondaryLabel = Color(0xFF98989F);
  static const Color tertiaryLabel = Color(0xFF5C5C61);

  /// systemOrange, dark. The safelight the app is named after, in the one
  /// colour iOS would actually use for it.
  static const Color tint = Color(0xFFFF9F0A);

  /// Segmented control, dark: track is systemFill, the chosen segment is the
  /// system grey that sits just above it.
  static const Color segmentedTrack = Color(0x3D767680);
  static const Color segmentedSelected = Color(0xFF636366);

  /// Sheet and card corners. iOS rounds the sheet 20 and its cells 10.
  static const double sheetRadius = 20;
  static const double cardRadius = 10;
  static const double controlRadius = 9;

  /// Content inset used by every grouped list, and the sheet's own margin.
  static const double inset = 16;

  /// iOS body/callout sizes. Android has no SF, so the system face carries the
  /// same sizes and weights instead.
  static const double titleSize = 17;
  static const double headlineSize = 17;
  static const double bodySize = 17;
  static const double calloutSize = 16;
  static const double subheadlineSize = 15;
  static const double footnoteSize = 13;
  static const double captionSize = 12;

  /// Minimum hit target. Anything drawn smaller gets its area padded out.
  static const double touchTarget = 44;
}
