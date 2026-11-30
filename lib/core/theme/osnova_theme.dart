import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum OsnovaThemeId {
  // Сторінка 1 (базові та ігрові)
  emeraldGold,
  nightNeon,
  cyberpunkNightCity,
  cyberpunkEdgerunner,
  eveningMafia,
  midnightAmethyst,
  naviEsports,
  gtaViceCity,
  spongeBob,
  // Сторінка 2 (кіно та фантастика)
  theMatrix,
  duneArrakis,
  starWars,
  bladeRunner2049,
  harryPotterSlytherin,
  tronLegacy,
  batmanGotham,
  avatarPandora,
  strangerThings,
}

enum OsnovaFontStyle {
  standard,
  cyberMono,
  cinematicSerif,
  roundedModern,
  boldDisplay,
}

class OsnovaFontConfig {
  final OsnovaFontStyle id;
  final String title;
  final String previewText;
  final String? fontFamily;
  final double letterSpacingBonus;

  const OsnovaFontConfig({
    required this.id,
    required this.title,
    required this.previewText,
    this.fontFamily,
    this.letterSpacingBonus = 0.0,
  });
}

class OsnovaPalette {
  final OsnovaThemeId id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color bgDark;
  final Color bgDeep;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color gold;
  final Color goldBright;
  final Color creamText;
  final Color sageMuted;
  final Color liveGreen;
  final Color neonGlow;
  final bool isNeon;
  final bool isCyberpunk;
  final bool hasMatrixRain;

  const OsnovaPalette({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bgDark,
    required this.bgDeep,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.gold,
    required this.goldBright,
    required this.creamText,
    required this.sageMuted,
    required this.liveGreen,
    required this.neonGlow,
    this.isNeon = false,
    this.isCyberpunk = false,
    this.hasMatrixRain = false,
  });

  List<Color> get cardGradientColors => [
        surfaceCard,
        bgDark,
      ];

  List<Color> get cardActiveGradientColors => [
        surfaceElevated,
        surfaceCard,
      ];
}

class OsnovaTheme {
  static const _prefKeyTheme = 'osnova_selected_theme';
  static const _prefKeyFont = 'osnova_selected_font';

  static final ValueNotifier<OsnovaThemeId> themeNotifier =
      ValueNotifier<OsnovaThemeId>(OsnovaThemeId.emeraldGold);

  static final ValueNotifier<OsnovaFontStyle> fontNotifier =
      ValueNotifier<OsnovaFontStyle>(OsnovaFontStyle.standard);

  static const List<OsnovaFontConfig> fonts = [
    OsnovaFontConfig(
      id: OsnovaFontStyle.standard,
      title: 'Стандартний',
      previewText: 'Aa • OSNOVA',
      fontFamily: null,
    ),
    OsnovaFontConfig(
      id: OsnovaFontStyle.cyberMono,
      title: 'Matrix / Code',
      previewText: '01 • MONO',
      fontFamily: 'monospace',
      letterSpacingBonus: 0.4,
    ),
    OsnovaFontConfig(
      id: OsnovaFontStyle.cinematicSerif,
      title: 'Кінокласика',
      previewText: 'Aa • SERIF',
      fontFamily: 'serif',
      letterSpacingBonus: 0.3,
    ),
    OsnovaFontConfig(
      id: OsnovaFontStyle.roundedModern,
      title: 'Неон Sans',
      previewText: 'Aa • SANS',
      fontFamily: 'sans-serif-light',
      letterSpacingBonus: 0.6,
    ),
    OsnovaFontConfig(
      id: OsnovaFontStyle.boldDisplay,
      title: 'Кібер-блок',
      previewText: 'AA • BLACK',
      fontFamily: 'sans-serif-condensed',
      letterSpacingBonus: 0.5,
    ),
  ];

  static const Map<OsnovaThemeId, OsnovaPalette> palettes = {
    // === СТОРІНКА 1 ===
    OsnovaThemeId.emeraldGold: OsnovaPalette(
      id: OsnovaThemeId.emeraldGold,
      title: 'Смарагд і Золото',
      subtitle: 'Фірмова класика OSNOVA',
      icon: Icons.auto_awesome_rounded,
      bgDark: Color(0xFF0A1D17),
      bgDeep: Color(0xFF06120E),
      surfaceCard: Color(0xFF102A22),
      surfaceElevated: Color(0xFF173A2F),
      gold: Color(0xFFD4AF37),
      goldBright: Color(0xFFF3D56B),
      creamText: Color(0xFFF5F1E3),
      sageMuted: Color(0xFF8FA99E),
      liveGreen: Color(0xFF2EE58F),
      neonGlow: Color(0xFFD4AF37),
    ),
    OsnovaThemeId.nightNeon: OsnovaPalette(
      id: OsnovaThemeId.nightNeon,
      title: 'Нічний Неон',
      subtitle: 'Зелене неонове світіння рамок',
      icon: Icons.bolt_rounded,
      bgDark: Color(0xFF061611),
      bgDeep: Color(0xFF030D0A),
      surfaceCard: Color(0xFF0B241C),
      surfaceElevated: Color(0xFF12382B),
      gold: Color(0xFF18E07A),
      goldBright: Color(0xFF69FFB0),
      creamText: Color(0xFFEFFFF6),
      sageMuted: Color(0xFF7CB69B),
      liveGreen: Color(0xFF00FF88),
      neonGlow: Color(0xFF00FF88),
      isNeon: true,
    ),
    OsnovaThemeId.cyberpunkNightCity: OsnovaPalette(
      id: OsnovaThemeId.cyberpunkNightCity,
      title: 'Cyberpunk: Night City',
      subtitle: 'Неоновий ціан та маджента 2077',
      icon: Icons.memory_rounded,
      bgDark: Color(0xFF0B1026),
      bgDeep: Color(0xFF060917),
      surfaceCard: Color(0xFF131B3D),
      surfaceElevated: Color(0xFF1B2654),
      gold: Color(0xFF00E5FF),
      goldBright: Color(0xFFFF2A85),
      creamText: Color(0xFFF0F7FF),
      sageMuted: Color(0xFF8B9DC3),
      liveGreen: Color(0xFF00F5D4),
      neonGlow: Color(0xFF00E5FF),
      isNeon: true,
      isCyberpunk: true,
    ),
    OsnovaThemeId.cyberpunkEdgerunner: OsnovaPalette(
      id: OsnovaThemeId.cyberpunkEdgerunner,
      title: 'Cyberpunk: Edgerunner',
      subtitle: 'Кібер-жовтий та біо-блакитний',
      icon: Icons.flash_on_rounded,
      bgDark: Color(0xFF18150C),
      bgDeep: Color(0xFF0E0C06),
      surfaceCard: Color(0xFF262112),
      surfaceElevated: Color(0xFF362F19),
      gold: Color(0xFFFCEE09),
      goldBright: Color(0xFF00F0FF),
      creamText: Color(0xFFFFFDE7),
      sageMuted: Color(0xFFB5AE84),
      liveGreen: Color(0xFF00F0FF),
      neonGlow: Color(0xFFFCEE09),
      isNeon: true,
      isCyberpunk: true,
    ),
    OsnovaThemeId.eveningMafia: OsnovaPalette(
      id: OsnovaThemeId.eveningMafia,
      title: 'Вечірня Мафія',
      subtitle: 'Атмосфера турнірів та ночі',
      icon: Icons.masks_rounded,
      bgDark: Color(0xFF1B0C10),
      bgDeep: Color(0xFF110609),
      surfaceCard: Color(0xFF2A1219),
      surfaceElevated: Color(0xFF3B1923),
      gold: Color(0xFFE05263),
      goldBright: Color(0xFFFFB703),
      creamText: Color(0xFFFAF0F2),
      sageMuted: Color(0xFFB88C94),
      liveGreen: Color(0xFF2EE58F),
      neonGlow: Color(0xFFE05263),
    ),
    OsnovaThemeId.midnightAmethyst: OsnovaPalette(
      id: OsnovaThemeId.midnightAmethyst,
      title: 'Північний Аметист',
      subtitle: 'Лаунж та ігрова зона PS5',
      icon: Icons.nightlight_round,
      bgDark: Color(0xFF120D24),
      bgDeep: Color(0xFF0A0716),
      surfaceCard: Color(0xFF1D1538),
      surfaceElevated: Color(0xFF291E4F),
      gold: Color(0xFFA855F7),
      goldBright: Color(0xFFE9D5FF),
      creamText: Color(0xFFF6F2FF),
      sageMuted: Color(0xFF9E8FB8),
      liveGreen: Color(0xFF34D399),
      neonGlow: Color(0xFFC084FC),
      isNeon: true,
    ),
    OsnovaThemeId.naviEsports: OsnovaPalette(
      id: OsnovaThemeId.naviEsports,
      title: 'Natus Vincere',
      subtitle: 'Born to Win • Чорно-жовтий кіберспорт',
      icon: Icons.emoji_events_rounded,
      bgDark: Color(0xFF121212),
      bgDeep: Color(0xFF080808),
      surfaceCard: Color(0xFF1E1E1A),
      surfaceElevated: Color(0xFF2C2C24),
      gold: Color(0xFFFFED00),
      goldBright: Color(0xFFFFF566),
      creamText: Color(0xFFFFFFFF),
      sageMuted: Color(0xFFA3A396),
      liveGreen: Color(0xFFFFED00),
      neonGlow: Color(0xFFFFED00),
      isNeon: true,
    ),
    OsnovaThemeId.gtaViceCity: OsnovaPalette(
      id: OsnovaThemeId.gtaViceCity,
      title: 'GTA VI: Vice City',
      subtitle: 'Leonida Sunset • Неон та захід сонця',
      icon: Icons.wb_twilight_rounded,
      bgDark: Color(0xFF1D0D2B),
      bgDeep: Color(0xFF11061A),
      surfaceCard: Color(0xFF2D1442),
      surfaceElevated: Color(0xFF3E1C5B),
      gold: Color(0xFFFF4DA6),
      goldBright: Color(0xFF00F5D4),
      creamText: Color(0xFFFFF2FA),
      sageMuted: Color(0xFFB892C9),
      liveGreen: Color(0xFF00F5D4),
      neonGlow: Color(0xFFFF4DA6),
      isNeon: true,
      isCyberpunk: true,
    ),
    OsnovaThemeId.spongeBob: OsnovaPalette(
      id: OsnovaThemeId.spongeBob,
      title: 'SpongeBob',
      subtitle: 'Bikini Bottom • Океан і жовтий настрій',
      icon: Icons.waves_rounded,
      bgDark: Color(0xFF0A2239),
      bgDeep: Color(0xFF051424),
      surfaceCard: Color(0xFF113354),
      surfaceElevated: Color(0xFF194875),
      gold: Color(0xFFFFD60A),
      goldBright: Color(0xFF4CC9F0),
      creamText: Color(0xFFF8FDFF),
      sageMuted: Color(0xFF8ECAE6),
      liveGreen: Color(0xFF4CC9F0),
      neonGlow: Color(0xFFFFD60A),
    ),

    // === СТОРІНКА 2 (КІНОТЕМИ) ===
    OsnovaThemeId.theMatrix: OsnovaPalette(
      id: OsnovaThemeId.theMatrix,
      title: 'The Matrix',
      subtitle: 'Цифровий код та зелений дощ 01',
      icon: Icons.terminal_rounded,
      bgDark: Color(0xFF031107),
      bgDeep: Color(0xFF010803),
      surfaceCard: Color(0xFF071F0E),
      surfaceElevated: Color(0xFF0D3318),
      gold: Color(0xFF00FF41),
      goldBright: Color(0xFF9DFF9E),
      creamText: Color(0xFFE6FFE9),
      sageMuted: Color(0xFF56A868),
      liveGreen: Color(0xFF00FF41),
      neonGlow: Color(0xFF00FF41),
      isNeon: true,
      isCyberpunk: true,
      hasMatrixRain: true,
    ),
    OsnovaThemeId.duneArrakis: OsnovaPalette(
      id: OsnovaThemeId.duneArrakis,
      title: 'Dune: Arrakis',
      subtitle: 'Піски Арракісу та блакить спеції',
      icon: Icons.wb_sunny_rounded,
      bgDark: Color(0xFF1F160D),
      bgDeep: Color(0xFF120C06),
      surfaceCard: Color(0xFF302214),
      surfaceElevated: Color(0xFF422F1C),
      gold: Color(0xFFE09F3E),
      goldBright: Color(0xFF48CAE4),
      creamText: Color(0xFFFDF6EC),
      sageMuted: Color(0xFFC2A887),
      liveGreen: Color(0xFF48CAE4),
      neonGlow: Color(0xFFE09F3E),
    ),
    OsnovaThemeId.starWars: OsnovaPalette(
      id: OsnovaThemeId.starWars,
      title: 'Star Wars: Force',
      subtitle: 'Світлові мечі • Ситхи та Джедаї',
      icon: Icons.auto_fix_high_rounded,
      bgDark: Color(0xFF090B10),
      bgDeep: Color(0xFF040508),
      surfaceCard: Color(0xFF131722),
      surfaceElevated: Color(0xFF1E2436),
      gold: Color(0xFFFF2A2A),
      goldBright: Color(0xFF38BDF8),
      creamText: Color(0xFFF8FAFC),
      sageMuted: Color(0xFF94A3B8),
      liveGreen: Color(0xFF38BDF8),
      neonGlow: Color(0xFFFF2A2A),
      isNeon: true,
    ),
    OsnovaThemeId.bladeRunner2049: OsnovaPalette(
      id: OsnovaThemeId.bladeRunner2049,
      title: 'Blade Runner 2049',
      subtitle: 'Неоновий Лос-Анджелес та туман',
      icon: Icons.blur_on_rounded,
      bgDark: Color(0xFF1D100B),
      bgDeep: Color(0xFF100805),
      surfaceCard: Color(0xFF2E1911),
      surfaceElevated: Color(0xFF402318),
      gold: Color(0xFFFF6B2B),
      goldBright: Color(0xFF00E5FF),
      creamText: Color(0xFFFFF4EE),
      sageMuted: Color(0xFFC49A88),
      liveGreen: Color(0xFF00E5FF),
      neonGlow: Color(0xFFFF6B2B),
      isNeon: true,
      isCyberpunk: true,
    ),
    OsnovaThemeId.harryPotterSlytherin: OsnovaPalette(
      id: OsnovaThemeId.harryPotterSlytherin,
      title: 'Hogwarts: Slytherin',
      subtitle: 'Магія підземель • Смарагд і срібло',
      icon: Icons.castle_rounded,
      bgDark: Color(0xFF091914),
      bgDeep: Color(0xFF040D0A),
      surfaceCard: Color(0xFF112921),
      surfaceElevated: Color(0xFF1A3D31),
      gold: Color(0xFF2A9D8F),
      goldBright: Color(0xFFE2E8F0),
      creamText: Color(0xFFF1F5F9),
      sageMuted: Color(0xFF8FA8A0),
      liveGreen: Color(0xFF2A9D8F),
      neonGlow: Color(0xFF52B788),
    ),
    OsnovaThemeId.tronLegacy: OsnovaPalette(
      id: OsnovaThemeId.tronLegacy,
      title: 'Tron: Legacy',
      subtitle: 'Цифрова мережа • Електрик неон',
      icon: Icons.grid_4x4_rounded,
      bgDark: Color(0xFF050E17),
      bgDeep: Color(0xFF02070C),
      surfaceCard: Color(0xFF0A1B2B),
      surfaceElevated: Color(0xFF112C45),
      gold: Color(0xFF00D4FF),
      goldBright: Color(0xFF90E0EF),
      creamText: Color(0xFFEAFBFF),
      sageMuted: Color(0xFF6EA4BF),
      liveGreen: Color(0xFF00D4FF),
      neonGlow: Color(0xFF00D4FF),
      isNeon: true,
      isCyberpunk: true,
    ),
    OsnovaThemeId.batmanGotham: OsnovaPalette(
      id: OsnovaThemeId.batmanGotham,
      title: 'Batman: Gotham',
      subtitle: 'Темний лицар • Нічний Ґотем',
      icon: Icons.shield_moon_rounded,
      bgDark: Color(0xFF0F1115),
      bgDeep: Color(0xFF07080A),
      surfaceCard: Color(0xFF1A1D24),
      surfaceElevated: Color(0xFF262A34),
      gold: Color(0xFFF5B700),
      goldBright: Color(0xFFFFD65A),
      creamText: Color(0xFFF3F4F6),
      sageMuted: Color(0xFF9CA3AF),
      liveGreen: Color(0xFFF5B700),
      neonGlow: Color(0xFFF5B700),
    ),
    OsnovaThemeId.avatarPandora: OsnovaPalette(
      id: OsnovaThemeId.avatarPandora,
      title: 'Avatar: Pandora',
      subtitle: 'Нічний біолюмінесцентний ліс',
      icon: Icons.forest_rounded,
      bgDark: Color(0xFF071926),
      bgDeep: Color(0xFF030D14),
      surfaceCard: Color(0xFF0E2A3D),
      surfaceElevated: Color(0xFF163E59),
      gold: Color(0xFF00F5D4),
      goldBright: Color(0xFFB5179E),
      creamText: Color(0xFFE8FFF9),
      sageMuted: Color(0xFF7BB5C9),
      liveGreen: Color(0xFF00F5D4),
      neonGlow: Color(0xFF00F5D4),
      isNeon: true,
    ),
    OsnovaThemeId.strangerThings: OsnovaPalette(
      id: OsnovaThemeId.strangerThings,
      title: 'Stranger Things',
      subtitle: 'Hawkins 80s • Виворіт та неон',
      icon: Icons.flashlight_on_rounded,
      bgDark: Color(0xFF170709),
      bgDeep: Color(0xFF0B0304),
      surfaceCard: Color(0xFF260C10),
      surfaceElevated: Color(0xFF381218),
      gold: Color(0xFFFF1E27),
      goldBright: Color(0xFFFF758F),
      creamText: Color(0xFFFFF0F3),
      sageMuted: Color(0xFFB37A82),
      liveGreen: Color(0xFFFF1E27),
      neonGlow: Color(0xFFFF1E27),
      isNeon: true,
    ),
  };

  static OsnovaThemeId get currentTheme => themeNotifier.value;
  static OsnovaPalette get current => palettes[currentTheme]!;

  static OsnovaFontStyle get currentFontStyle => fontNotifier.value;
  static OsnovaFontConfig get currentFont =>
      fonts.firstWhere((f) => f.id == currentFontStyle);

  static String? get fontFamily => currentFont.fontFamily;

  static Color get bgDark => current.bgDark;
  static Color get bgDeep => current.bgDeep;
  static Color get surfaceCard => current.surfaceCard;
  static Color get surfaceElevated => current.surfaceElevated;
  static Color get gold => current.gold;
  static Color get goldBright => current.goldBright;
  static Color get creamText => current.creamText;
  static Color get sageMuted => current.sageMuted;
  static Color get liveGreen => current.liveGreen;
  static Color get neonGlow => current.neonGlow;
  static bool get isNeon => current.isNeon;
  static bool get isCyberpunk => current.isCyberpunk;
  static bool get hasMatrixRain => current.hasMatrixRain;

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static LinearGradient get goldGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [goldBright, gold],
      );

  static LinearGradient get cardGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: current.cardGradientColors,
      );

  static LinearGradient get cardActiveGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: current.cardActiveGradientColors,
      );

  static IconData iconForCategory(String category, [String productName = '']) {
    final cat = category.toLowerCase();
    final name = productName.toLowerCase();

    if (cat.contains('холод') ||
        name.contains('тонік') ||
        name.contains('айс') ||
        name.contains('ice') ||
        name.contains('лимонад') ||
        name.contains('кола')) {
      return Icons.local_drink_rounded;
    }
    if (cat.contains('чай') || name.contains('чай') || name.contains('матча')) {
      return Icons.emoji_food_beverage_rounded;
    }
    if (cat.contains('какао') || name.contains('какао')) {
      return Icons.coffee_rounded;
    }
    if (cat.contains('смакол') ||
        cat.contains('десерт') ||
        cat.contains('їжа') ||
        name.contains('тост') ||
        name.contains('сендвіч') ||
        name.contains('спартак') ||
        name.contains('круасан')) {
      return Icons.lunch_dining_rounded;
    }
    if (cat.contains('послуг') ||
        cat.contains('ігри') ||
        name.contains('мафія') ||
        name.contains('ps5') ||
        name.contains('playstation') ||
        name.contains('квіз')) {
      return Icons.sports_esports_rounded;
    }
    if (cat.contains('додат') ||
        name.contains('сироп') ||
        name.contains('молоко')) {
      return Icons.add_circle_outline_rounded;
    }
    return Icons.local_cafe_rounded;
  }

  static OutlinedBorder adaptiveShape({
    double radius = 16,
    double bevel = 10,
    BorderSide side = BorderSide.none,
  }) {
    if (isCyberpunk) {
      return BeveledRectangleBorder(
        borderRadius: BorderRadius.circular(bevel),
        side: side,
      );
    }
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: side,
    );
  }

  static Future<void> applySystemUiStyle() async {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: bgDeep,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  static Future<void> loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_prefKeyTheme);
    if (savedTheme != null) {
      final match = OsnovaThemeId.values.where((e) => e.name == savedTheme);
      if (match.isNotEmpty) {
        themeNotifier.value = match.first;
      }
    }

    final savedFont = prefs.getString(_prefKeyFont);
    if (savedFont != null) {
      final matchFont =
          OsnovaFontStyle.values.where((e) => e.name == savedFont);
      if (matchFont.isNotEmpty) {
        fontNotifier.value = matchFont.first;
      }
    }
  }

  static Future<void> setTheme(OsnovaThemeId id) async {
    if (themeNotifier.value == id) return;
    themeNotifier.value = id;
    await applySystemUiStyle();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKeyTheme, id.name);
  }

  static Future<void> setFont(OsnovaFontStyle style) async {
    if (fontNotifier.value == style) return;
    fontNotifier.value = style;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKeyFont, style.name);
  }

  static ThemeData buildTheme([OsnovaThemeId? themeId]) {
    final p = themeId != null ? palettes[themeId]! : current;
    final font = currentFont;
    final base = ThemeData.dark(useMaterial3: true);

    TextStyle? applyFont(TextStyle? s) {
      if (s == null) return null;
      return s.copyWith(
        fontFamily: font.fontFamily,
        letterSpacing: (s.letterSpacing ?? 0.0) + font.letterSpacingBonus,
      );
    }

    final customTextTheme = base.textTheme.copyWith(
      displayLarge: applyFont(base.textTheme.displayLarge),
      displayMedium: applyFont(base.textTheme.displayMedium),
      displaySmall: applyFont(base.textTheme.displaySmall),
      headlineLarge: applyFont(base.textTheme.headlineLarge),
      headlineMedium: applyFont(base.textTheme.headlineMedium),
      headlineSmall: applyFont(base.textTheme.headlineSmall),
      titleLarge: applyFont(base.textTheme.titleLarge),
      titleMedium: applyFont(base.textTheme.titleMedium),
      titleSmall: applyFont(base.textTheme.titleSmall),
      bodyLarge: applyFont(base.textTheme.bodyLarge),
      bodyMedium: applyFont(base.textTheme.bodyMedium),
      bodySmall: applyFont(base.textTheme.bodySmall),
      labelLarge: applyFont(base.textTheme.labelLarge),
      labelMedium: applyFont(base.textTheme.labelMedium),
      labelSmall: applyFont(base.textTheme.labelSmall),
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.bgDark,
      textTheme: customTextTheme,
      primaryTextTheme: customTextTheme,
      colorScheme: ColorScheme.dark(
        primary: p.gold,
        secondary: p.goldBright,
        surface: p.surfaceCard,
        onPrimary: p.bgDark,
        onSecondary: p.bgDark,
        onSurface: p.creamText,
      ),
      dividerColor: p.gold.withValues(alpha: 0.25),
    );
  }
}