import 'package:material_ui/material_ui.dart';

/// Colours taken from Iznik tiles, the ceramics of the Ottoman sultans: cobalt,
/// turquoise and a sparing touch of bole red. They are greyed, on soft grey and
/// charcoal rather than white and navy, so the app is easy on the eyes.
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
    required this.button,
    required this.onButton,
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

  /// Filled buttons and selected controls. Quieter than [cobalt], which is
  /// tuned for text, because these cover far more of the screen.
  final Color button;
  final Color onButton;

  // On the panel, in both modes.
  static const onPanel = Color(0xFFEEF0F4);
  static const onPanelMuted = Color(0xFFC2C8D6);
  static const panelTurquoise = Color(0xFF8CC9C2);
  static const panelBole = Color(0xFFEFB5A3);

  static const light = Glaze(
    ground: Color(0xFFE3E5E9),
    surface: Color(0xFFF1F2F4),
    ink: Color(0xFF262B38),
    muted: Color(0xFF565C6A),
    line: Color(0xFFCDD1D8),
    cobalt: Color(0xFF3B5287),
    turquoise: Color(0xFF3C8582),
    turquoiseInk: Color(0xFF2B6765),
    bole: Color(0xFFA2472F),
    panel: Color(0xFF3A4A70),
    button: Color(0xFF43598C),
    onButton: Color(0xFFF1F2F4),
  );

  static const dark = Glaze(
    ground: Color(0xFF16181C),
    surface: Color(0xFF212429),
    ink: Color(0xFFDFE1E6),
    muted: Color(0xFFA0A5AF),
    line: Color(0xFF383C44),
    cobalt: Color(0xFFA3B3D6),
    turquoise: Color(0xFF559C97),
    turquoiseInk: Color(0xFF8FC4BE),
    bole: Color(0xFFDE9A84),
    panel: Color(0xFF292E3A),
    button: Color(0xFF46526F),
    onButton: Color(0xFFE6E8ED),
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

/// For [FilledButton.tonal], which would otherwise take the main button's fill.
ButtonStyle quietButton(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return FilledButton.styleFrom(
    backgroundColor: colors.secondaryContainer,
    foregroundColor: colors.onSecondaryContainer,
  );
}

ThemeData buildTheme(Brightness brightness) {
  final g = brightness == Brightness.light ? Glaze.light : Glaze.dark;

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
      onPrimary: g.surface,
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
        backgroundColor: g.button,
        foregroundColor: g.onButton,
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
      backgroundColor: g.button,
      foregroundColor: g.onButton,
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
          (s) => s.contains(WidgetState.selected) ? g.button : g.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? g.onButton : g.ink,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: g.surface,
      selectedColor: g.button,
      side: BorderSide(color: g.line),
      showCheckmark: false,
      labelStyle: text.labelMedium,
      secondaryLabelStyle: text.labelMedium!.copyWith(color: g.onButton),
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
