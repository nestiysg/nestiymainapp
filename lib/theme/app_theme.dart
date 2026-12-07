import 'package:flutter/material.dart';

/// The app's colours and Material themes, in light and dark.
///
/// Surface, text and grey colours follow the theme in use: [ThemeService]
/// sets [isDark] and rebuilds the screens when the theme changes. Brand and
/// status colours are the same in both themes.
class AppTheme {
  AppTheme._();

  /// Whether the dark theme is showing (kept up to date by ThemeService).
  static bool isDark = false;

  // Brand and status colours (both themes)
  static const Color primaryColor = Color(0xFF70B275);
  static const Color primaryDarkColor = Color(0xFF1976D2);
  static const Color primaryLightColor = Color(0xFFBBDEFB);

  static const Color accentColor = Color(0xFFE72608);
  static const Color accentDarkColor = Color(0xFFC2185B);
  static const Color accentLightColor = Color(0xFFF50057);

  static const Color successColor = Color(0xFF4CAF50);
  static const Color errorColor = Color(0xFFEF233C);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color infoColor = Color(0xFF2196F3);

  static const Color darkGreenColor = Color(0xFF166534);

  /// Green for income amounts (a lighter green reads better on dark).
  static Color get incomeColor => isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);

  // Light palette
  static const _lightSurface = Color(0xFFFFFFFF);
  static const _lightBackground = Color(0xFFF4F7F5); // Glass theme page (Dec 2026)
  static const _lightText = Color(0xFF212121);
  static const _lightGrey = Color(0xFF64748B);
  static const _lightGreyTint1 = Color(0xFF94A3B8);
  static const _lightGreyTint2 = Color(0xFFF9FAFB);
  static const _lightDivider = Color(0xFFE5E7EB);

  // Dark palette: warm, slightly green-tinted greys so Nestiy's glow stands out.
  static const _darkSurface = Color(0xFF1C211E);
  static const _darkBackground = Color(0xFF141A18); // Glass theme page (Dec 2026)
  static const _darkText = Color(0xFFECEFEC);
  static const _darkGrey = Color(0xFFA7B2AA);
  static const _darkGreyTint1 = Color(0xFF7F8B83);
  static const _darkGreyTint2 = Color(0xFF242B27);
  static const _darkDivider = Color(0xFF323A35);

  /// Cards, sheets and fields (white in the light theme).
  static Color get white => isDark ? _darkSurface : _lightSurface;
  static Color get surfaceColor => white;
  static Color get backgroundColor => isDark ? _darkBackground : _lightBackground;

  /// Main text colour.
  static Color get textColor => isDark ? _darkText : _lightText;
  static Color get greyColor => isDark ? _darkGrey : _lightGrey;
  static Color get greyTint1 => isDark ? _darkGreyTint1 : _lightGreyTint1;

  /// Subtle fill for chips, tiles and placeholders.
  static Color get greyTint2 => isDark ? _darkGreyTint2 : _lightGreyTint2;
  static Color get dividerColor => isDark ? _darkDivider : _lightDivider;

  // Status boxes (alerts, budget banners). Light: pale fills with dark text.
  // Dark: deep tinted fills with light text, so they don't glare.
  static Color _pick(int light, int dark) => Color(isDark ? dark : light);

  static Color get warningSurface => _pick(0xFFFFF7ED, 0xFF2A2119);
  static Color get warningCream => _pick(0xFFF9F3EA, 0xFF2A2119);
  static Color get warningBorder => _pick(0xFFF0D7B6, 0xFF5C4128);
  static Color get warningBorderStrong => _pick(0xFFFED7AA, 0xFF5C4128);
  static Color get warningAccent => _pick(0xFFD65A0F, 0xFFFB923C);
  static Color get warningAccentStrong => _pick(0xFFEA580C, 0xFFFB923C);
  static Color get warningTitle => _pick(0xFF7C2D12, 0xFFFED7AA);
  static Color get warningText => _pick(0xFF9A4E20, 0xFFFDBA74);
  static Color get warningHeading => _pick(0xFF8C3B14, 0xFFFED7AA);

  static Color get cautionSurface => _pick(0xFFFEF3C7, 0xFF2D2614);
  static Color get cautionText => _pick(0xFFB45309, 0xFFFCD34D);

  static Color get dangerSurface => _pick(0xFFFEF2F2, 0xFF2C1A1A);
  static Color get dangerBorder => _pick(0xFFFEE2E2, 0xFF5A2A2A);

  /// Red text for over-budget and low stock (a lighter red reads better on dark).
  static Color get dangerText => _pick(0xFFE72608, 0xFFF87171);

  static Color get successSurface => _pick(0xFFF0FDF4, 0xFF15261B);
  static Color get successChip => _pick(0xFFDCFCE7, 0xFF1C3324);
  static Color get successBorder => _pick(0xFFBBF7D0, 0xFF25543A);
  static Color get successTitle => _pick(0xFF14532D, 0xFFBBF7D0);
  static Color get successText => _pick(0xFF3F7A4E, 0xFF86EFAC);
  static Color get successStrong => _pick(0xFF166534, 0xFF86EFAC);

  /// The app's muted green for "on track" amounts and selected chips.
  static Color get greenText => _pick(0xFF5A915F, 0xFF7CC383);

  /// A pale tint of [color] for highlight boxes, readable in both themes.
  static Color soft(Color color, [double lightAlpha = 0.12]) => color.withValues(alpha: isDark ? lightAlpha + 0.10 : lightAlpha);

  // ── Glass theme (Dec 2026): the Nestiy benchmark from My Wallet, values copied exactly
  //    (nestiysg/mywallet docs/glass-theme/README.md, final: fa0a8f3). ─────────────────────────────

  /// The glassy card (owner, Dec 2026, as in the approved mockup): see-through
  /// glass (a brighter sheen at the top left fading down), a 1 px bright edge
  /// drawn as an outline (so it takes no layout room) and, in the light theme,
  /// a soft shadow. No blur, so it costs nothing to draw.
  static BoxDecoration glass({double radius = 16}) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    // Thick glass (owner, Dec 2026, as in the mockup): the tile is one plain
    // colour; the thickness is in the rim (GlassRim): light along the top and
    // its corners, fainter down the sides, catching light again at the bottom,
    // with a soft inner highlight just under the top edge.
    color: isDark ? const Color(0xFF282E2B) : const Color(0xFFFBFCFB),
    // No shadow (owner): the rim alone gives the glass its thickness.
    border: GlassRim(dark: isDark),
  );

  /// A smaller glass square inside a glass card (a group's picture).
  static BoxDecoration glassInset({double radius = 16}) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    color: isDark ? const Color(0xFF353C38) : Colors.white.withValues(alpha: 0.85),
    boxShadow: [BoxShadow(color: isDark ? const Color(0xFF454C48) : Colors.white, spreadRadius: 1)],
  );

  /// Text fields on the glass pages.
  static Color get glassField => isDark ? const Color(0xFF242A27) : Colors.white.withValues(alpha: 0.88);

  /// A transaction row inside a day's glass card.
  static Color get glassRow => isDark ? const Color(0xFF272D2A) : Colors.white.withValues(alpha: 0.8);

  /// A bar's empty track (the mockup's #3D4341 in the dark theme).
  static Color get glassTrack => isDark ? const Color(0xFF3D4341) : const Color(0xFFE3E8E5);

  /// The bright green of the glassy look (chips, bars).
  static Color get glassGreen => isDark ? const Color(0xFF5EE08A) : const Color(0xFF2E9B57);

  /// The selected pill and main buttons: glossy green with a soft green glow.
  static List<BoxShadow> get greenGlow => [
    BoxShadow(color: const Color(0xFF2F8F4E).withValues(alpha: 0.45), blurRadius: 14, offset: const Offset(0, 4)),
  ];

  /// The selected period pill: glossy, but dark enough for white text.
  static const selectedGloss = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6FD08B), Color(0xFF2F8F4E)],
  );

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final surface = dark ? _darkSurface : _lightSurface;
    final background = dark ? _darkBackground : _lightBackground;
    final text = dark ? _darkText : _lightText;
    final grey = dark ? _darkGrey : _lightGrey;
    final greyTint1 = dark ? _darkGreyTint1 : _lightGreyTint1;
    final divider = dark ? _darkDivider : _lightDivider;
    final fill = dark ? _darkGreyTint2 : Colors.grey.shade100;

    TextStyle style(double size, FontWeight weight, Color color) => TextStyle(fontSize: size, fontWeight: weight, color: color);

    return ThemeData(
      fontFamily: 'Manrope',
      useMaterial3: true,
      brightness: brightness,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: divider,
      colorScheme: dark
          ? ColorScheme.dark(
              primary: primaryColor,
              onPrimary: Colors.white,
              secondary: accentColor,
              surface: surface,
              onSurface: text,
              error: errorColor,
            )
          : ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              secondary: accentColor,
              surface: surface,
              onSurface: text,
              error: errorColor,
            ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      dialogTheme: DialogThemeData(backgroundColor: surface),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: surface, modalBackgroundColor: surface),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(backgroundColor: surface),
      popupMenuTheme: PopupMenuThemeData(color: surface),
      // Buttons: rounded, flat and tinted (CustomButton adds the gradient
      // and glow for the main actions).
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2E7D32),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontFamily: 'Manrope', fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark ? const Color(0xFF7CC383) : const Color(0xFF2E7D32),
          backgroundColor: primaryColor.withValues(alpha: 0.10),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: BorderSide(color: primaryColor.withValues(alpha: 0.45), width: 1.2),
          textStyle: const TextStyle(fontFamily: 'Manrope', fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorColor, width: 2),
        ),
        labelStyle: TextStyle(color: grey, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: greyTint1),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: style(32, FontWeight.bold, text),
        displayMedium: style(28, FontWeight.bold, text),
        displaySmall: style(24, FontWeight.bold, text),
        headlineMedium: style(20, FontWeight.w600, text),
        headlineSmall: style(18, FontWeight.w600, text),
        titleLarge: style(16, FontWeight.w600, text),
        titleMedium: style(14, FontWeight.w500, text),
        bodyLarge: style(16, FontWeight.normal, text),
        bodyMedium: style(14, FontWeight.normal, dark ? _darkText : const Color(0xFF616161)),
        bodySmall: style(12, FontWeight.normal, grey),
        labelLarge: style(14, FontWeight.w600, text),
        labelSmall: style(12, FontWeight.w500, greyTint1),
      ),
    );
  }
}

/// The glass tile's rim: a light edge graded along the tile (brightest at the
/// top), plus an inner highlight under the top edge. Takes no layout room
/// (its dimensions are zero), so fixed-height tiles keep their size.
class GlassRim extends BoxBorder {
  const GlassRim({required this.dark});

  final bool dark;

  @override
  BorderSide get top => BorderSide.none;

  @override
  BorderSide get bottom => BorderSide.none;

  @override
  bool get isUniform => true;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ShapeBorder scale(double t) => this;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection, BoxShape shape = BoxShape.rectangle, BorderRadius? borderRadius}) {
    final radius = borderRadius ?? BorderRadius.zero;
    Color w(double a) => (dark ? const Color(0xFFE8F0EA) : Colors.white).withValues(alpha: a);
    // The rim: 1.6 px, brightest at the top, fainter down the sides, lighter again at the bottom.
    final outer = radius.toRRect(rect).deflate(0.8);
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark ? [w(0.34), w(0.14), w(0.08), w(0.16)] : [w(1), w(0.95), w(0.85), w(1)],
          stops: const [0, 0.25, 0.7, 1],
        ).createShader(rect),
    );
    // In the light theme, a fine darker line just outside the white rim, so it shows on the pale page.
    if (!dark) {
      canvas.drawRRect(
        radius.toRRect(rect).inflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFF1E5032).withValues(alpha: 0.08),
      );
    }
    // The inner highlight: a soft line just under the top edge, fading out by a fifth of the way down.
    canvas.drawRRect(
      radius.toRRect(rect).deflate(2.2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [w(dark ? 0.16 : 0.9), w(0)],
          stops: const [0, 0.22],
        ).createShader(rect),
    );
  }
}
