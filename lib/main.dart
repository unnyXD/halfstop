import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design.dart';
import 'editor_page.dart';

void main() {
  // A darkroom app should not hand the status bar a bright surface.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0A0908),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const HalfstopApp());
}

/// 半档 / Halfstop.
///
/// Palette: a darkroom at night — warm black, paper white, safelight amber.
/// The accent is the only saturated colour in the app; everything else is a
/// neutral so the photograph stays the loudest thing on screen.
class HalfstopApp extends StatelessWidget {
  const HalfstopApp({super.key});

  static const Color ink = Spk.label;
  static const Color dim = Spk.secondaryLabel;
  static const Color amber = Spk.tint;

  @override
  Widget build(BuildContext context) {
    final base = ColorScheme.fromSeed(
      seedColor: amber,
      brightness: Brightness.dark,
    ).copyWith(
      primary: amber,
      onPrimary: const Color(0xFF1A1108),
      surface: Spk.sheet,
      onSurface: ink,
      surfaceContainerHighest: Spk.cell,
      outline: Spk.separator,
      outlineVariant: Spk.separator,
    );

    return MaterialApp(
      title: '半档',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: base,
        useMaterial3: true,
        scaffoldBackgroundColor: Spk.background,
        splashFactory: InkSparkle.splashFactory,
        textTheme: _textTheme(base),
        dividerTheme: const DividerThemeData(
          color: Spk.separator,
          thickness: 0.5,
          space: 0.5,
        ),
        // The iOS slider: a 4pt track and a white thumb that floats over it.
        // Rows that need a different track still say so locally.
        sliderTheme: const SliderThemeData(
          trackHeight: 4,
          activeTrackColor: Spk.tint,
          inactiveTrackColor: Spk.sliderTrack,
          thumbColor: Spk.label,
          overlayColor: Color(0x1FFF9F0A),
          thumbShape: RoundSliderThumbShape(
            enabledThumbRadius: 11,
            elevation: 2,
            pressedElevation: 3,
          ),
          overlayShape: RoundSliderOverlayShape(overlayRadius: 22),
          disabledActiveTrackColor: Spk.sliderTrack,
          disabledInactiveTrackColor: Spk.sliderTrack,
          disabledThumbColor: Spk.tertiaryLabel,
        ),
        // systemGreen, as every iOS switch is, whatever the app's tint.
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Spk.label
                : const Color(0xFFEBEBF5),
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? const Color(0xFF34C759)
                : Spk.cellHighlighted,
          ),
          trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: amber,
            foregroundColor: const Color(0xFF1A1108),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            side: const BorderSide(color: Color(0xFF3A342C)),
            textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Spk.cell,
          contentTextStyle: TextStyle(color: ink),
          behavior: SnackBarBehavior.floating,
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Spk.sheet,
          surfaceTintColor: Colors.transparent,
          dragHandleColor: Spk.tertiaryLabel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(Spk.sheetRadius),
            ),
          ),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: Spk.sheet,
          surfaceTintColor: Colors.transparent,
        ),
        popupMenuTheme: const PopupMenuThemeData(
          color: Spk.cell,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const EditorPage(),
    );
  }

  /// One scale, tuned for a dark surface: slightly tighter tracking on the
  /// large sizes, tabular figures everywhere a number is compared.
  /// iOS's type scale, in the system face. Tracking is negative where the size
  /// is large and near zero where it is small — one fixed letter-spacing for
  /// every size is how a scale starts looking off.
  TextTheme _textTheme(ColorScheme scheme) {
    return TextTheme(
      titleLarge: const TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: ink,
        height: 1.15,
      ),
      titleMedium: const TextStyle(
        fontSize: Spk.headlineSize,
        fontWeight: FontWeight.w600,
        color: ink,
        letterSpacing: -0.2,
      ),
      bodyMedium: const TextStyle(
        fontSize: Spk.subheadlineSize,
        color: ink,
        height: 1.3,
        letterSpacing: -0.1,
      ),
      bodySmall: const TextStyle(
        fontSize: Spk.footnoteSize,
        color: dim,
        height: 1.35,
      ),
      labelLarge: const TextStyle(
        fontSize: Spk.subheadlineSize,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: ink,
      ),
      labelMedium: const TextStyle(
        fontSize: Spk.footnoteSize,
        fontWeight: FontWeight.w400,
        color: dim,
      ),
      labelSmall: const TextStyle(
        fontSize: Spk.captionSize,
        fontWeight: FontWeight.w400,
        color: dim,
      ),
    );
  }
}
