import 'package:material_ui/material_ui.dart';

/// Colours taken from Iznik tiles, the ceramics of the Ottoman sultans: cobalt
/// and turquoise under a white glaze, with a sparing touch of bole red.
@immutable
class Glaze extends ThemeExtension<Glaze> {
  const Glaze({
    required this.ground,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.cobalt,
    required this.turquoise,
    required this.turquoiseInk,
    required this.bole,
    required this.panel,
  });

  final Color ground;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color line;
  final Color cobalt;
  final Color turquoise;

  /// Turquoise dark enough for text.
  final Color turquoiseInk;

  /// Warnings and overspending only.
  final Color bole;

  /// Background of the tiled header, the same family in both modes.
  final Color panel;

  // On the panel, in both modes.
  static const onPanel = Color(0xFFFFFFFF);
  static const onPanelMuted = Color(0xFFCBD6FF);
  static const panelTurquoise = Color(0xFF6FE3DC);
  static const panelBole = Color(0xFFFF9B80);

  static const light = Glaze(
    ground: Color(0xFFF1F5FB),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF14204A),
    muted: Color(0xFF566184),
    line: Color(0xFFDAE2F0),
    cobalt: Color(0xFF2447B5),
    turquoise: Color(0xFF0E9AA0),
    turquoiseInk: Color(0xFF08727A),
    bole: Color(0xFFBF3519),
    panel: Color(0xFF2040A6),
  );

  static const dark = Glaze(
    ground: Color(0xFF0B1230),
    surface: Color(0xFF141E42),
    ink: Color(0xFFEDF1FF),
    muted: Color(0xFFA3AED3),
    line: Color(0xFF29356A),
    cobalt: Color(0xFF5B7BEA),
    turquoise: Color(0xFF17A3A6),
    turquoiseInk: Color(0xFF5FD6D2),
    bole: Color(0xFFFF8A6E),
    panel: Color(0xFF1B3488),
  );

  @override
  Glaze copyWith() => this;

  @override
  Glaze lerp(Glaze? other, double t) => t < 0.5 ? this : other ?? this;
}

extension ThemeX on BuildContext {
  Glaze get glaze => Theme.of(this).extension<Glaze>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

ThemeData buildTheme(Brightness brightness) {
  final g = brightness == Brightness.light ? Glaze.light : Glaze.dark;
  final onCobalt = brightness == Brightness.light ? Colors.white : g.ground;

  TextStyle display(double size, double weight, {double height = 1.3}) =>
      TextStyle(
        fontFamily: 'Alexandria',
        letterSpacing: 0,
        fontSize: size,
        height: height,
        fontWeight: FontWeight.lerp(
          FontWeight.w100,
          FontWeight.w900,
          (weight - 100) / 800,
        ),
        fontVariations: [FontVariation.weight(weight)],
        color: g.ink,
      );
  TextStyle body(double size, FontWeight weight, {Color? color}) => TextStyle(
    fontFamily: 'Plex Arabic',
    // Any tracking breaks the joins between Arabic letters.
    letterSpacing: 0,
    fontSize: size,
    height: 1.5,
    fontWeight: weight,
    color: color ?? g.ink,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  final text = TextTheme(
    displayLarge: display(44, 600, height: 1.15),
    headlineMedium: display(26, 600),
    titleLarge: display(20, 600),
    titleMedium: display(16, 500),
    titleSmall: body(14, FontWeight.w600),
    bodyLarge: body(16, FontWeight.w400),
    bodyMedium: body(15, FontWeight.w400),
    bodySmall: body(13, FontWeight.w400, color: g.muted),
    labelLarge: body(15, FontWeight.w600),
    labelMedium: body(13, FontWeight.w500),
    labelSmall: body(12, FontWeight.w500),
  );
  const radius = BorderRadius.all(Radius.circular(12));

  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: g.ground,
    fontFamily: 'Plex Arabic',
    textTheme: text,
    extensions: [g],
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: g.cobalt,
      onPrimary: onCobalt,
      secondary: g.turquoiseInk,
      onSecondary: g.surface,
      secondaryContainer: Color.alphaBlend(
        g.cobalt.withValues(alpha: .14),
        g.surface,
      ),
      onSecondaryContainer: g.ink,
      error: g.bole,
      onError: g.surface,
      surface: g.surface,
      onSurface: g.ink,
      onSurfaceVariant: g.muted,
      outline: g.muted,
      outlineVariant: g.line,
      surfaceTint: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(color: g.line, space: 1, thickness: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: g.ground,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: g.surface,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelSmall!.copyWith(
          color: s.contains(WidgetState.selected) ? g.ink : g.muted,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 50),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 50),
        side: BorderSide(color: g.line),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: text.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: g.cobalt,
      foregroundColor: onCobalt,
      elevation: 2,
      extendedTextStyle: text.labelLarge,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: g.ground,
      labelStyle: text.bodyMedium!.copyWith(color: g.muted),
      hintStyle: text.bodyMedium!.copyWith(color: g.muted),
      helperStyle: text.bodySmall,
      helperMaxLines: 3,
      errorMaxLines: 3,
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: g.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: g.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: g.cobalt, width: 2),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 46)),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: radius),
        ),
        side: WidgetStatePropertyAll(BorderSide(color: g.line)),
        textStyle: WidgetStatePropertyAll(text.labelLarge),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? g.cobalt : g.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? onCobalt : g.ink,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: g.surface,
      selectedColor: g.cobalt,
      side: BorderSide(color: g.line),
      showCheckmark: false,
      labelStyle: text.labelMedium,
      secondaryLabelStyle: text.labelMedium!.copyWith(color: onCobalt),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: g.surface,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: g.surface,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: g.ink,
      contentTextStyle: text.bodyMedium!.copyWith(color: g.ground),
      actionTextColor: brightness == Brightness.light
          ? Glaze.panelTurquoise
          : g.panel,
    ),
  );
}
