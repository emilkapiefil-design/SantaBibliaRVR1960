import 'package:flutter/material.dart';
import '../services/app_state.dart';

class AppColors {
  static const navy = Color(0xFF071D49);
  static const navy2 = Color(0xFF0B2860);
  static const blue = Color(0xFF1261B5);
  static const blueDeep = Color(0xFF163A63);
  static const gold = Color(0xFFF2C65B);
  static const goldDark = Color(0xFFA98743);
  static const cream = Color(0xFFF4EDDF);
  static const parchment = Color(0xFFF7F0DE);
  static const parchmentDark = Color(0xFFEDE1C6);
  static const ink = Color(0xFF2A241A);
  static const white = Colors.white;
}

class AppPalette {
  final String id;
  final String name;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color button;
  final Color highlight;
  final Color text;
  final Color selection;
  final Color scaffoldLight;
  final Color scaffoldDark;

  const AppPalette({
    required this.id,
    required this.name,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.button,
    required this.highlight,
    required this.text,
    required this.selection,
    required this.scaffoldLight,
    required this.scaffoldDark,
  });
}

class AppPalettes {
  static const List<AppPalette> all = [
    AppPalette(
      id: 'azul_dorado',
      name: 'Azul marino y dorado',
      primary: Color(0xFF071D49),
      secondary: Color(0xFF0B2860),
      accent: Color(0xFFF2C65B),
      button: Color(0xFFA98743),
      highlight: Color(0x55F2C65B),
      text: Color(0xFF2A241A),
      selection: Color(0xFFF2C65B),
      scaffoldLight: Color(0xFFF5F2EA),
      scaffoldDark: Color(0xFF08142A),
    ),
    AppPalette(
      id: 'azul_celestial',
      name: 'Azul celestial',
      primary: Color(0xFF0E3B75),
      secondary: Color(0xFF1261B5),
      accent: Color(0xFF8CD3FF),
      button: Color(0xFF1D74D0),
      highlight: Color(0x448CD3FF),
      text: Color(0xFF17263A),
      selection: Color(0xFF6BC2FF),
      scaffoldLight: Color(0xFFF1F6FB),
      scaffoldDark: Color(0xFF071933),
    ),
    AppPalette(
      id: 'pergamino_clasico',
      name: 'Pergamino clásico',
      primary: Color(0xFF5C4224),
      secondary: Color(0xFF7D5A32),
      accent: Color(0xFFD6A84E),
      button: Color(0xFF9C7233),
      highlight: Color(0x44D6A84E),
      text: Color(0xFF2C2013),
      selection: Color(0xFFD6A84E),
      scaffoldLight: Color(0xFFF7F0DE),
      scaffoldDark: Color(0xFF1F170E),
    ),
    AppPalette(
      id: 'marron_antiguo',
      name: 'Marrón antiguo',
      primary: Color(0xFF3E2723),
      secondary: Color(0xFF5D4037),
      accent: Color(0xFFE0B46B),
      button: Color(0xFF8D6E63),
      highlight: Color(0x44E0B46B),
      text: Color(0xFF261815),
      selection: Color(0xFFE0B46B),
      scaffoldLight: Color(0xFFF4ECE6),
      scaffoldDark: Color(0xFF1A100D),
    ),
    AppPalette(
      id: 'verde_oliva',
      name: 'Verde oliva',
      primary: Color(0xFF253B28),
      secondary: Color(0xFF36553A),
      accent: Color(0xFFD9C06C),
      button: Color(0xFF6B8A47),
      highlight: Color(0x44D9C06C),
      text: Color(0xFF1B271C),
      selection: Color(0xFFD9C06C),
      scaffoldLight: Color(0xFFF2F4EC),
      scaffoldDark: Color(0xFF0E1B10),
    ),
    AppPalette(
      id: 'vino_dorado',
      name: 'Vino y dorado',
      primary: Color(0xFF4A1525),
      secondary: Color(0xFF6B2037),
      accent: Color(0xFFF0C45C),
      button: Color(0xFF9C3853),
      highlight: Color(0x44F0C45C),
      text: Color(0xFF2B131A),
      selection: Color(0xFFF0C45C),
      scaffoldLight: Color(0xFFF8F0F2),
      scaffoldDark: Color(0xFF1F080F),
    ),
    AppPalette(
      id: 'gris_elegante',
      name: 'Gris elegante',
      primary: Color(0xFF263238),
      secondary: Color(0xFF37474F),
      accent: Color(0xFFD4AF37),
      button: Color(0xFF546E7A),
      highlight: Color(0x44D4AF37),
      text: Color(0xFF1E2428),
      selection: Color(0xFFD4AF37),
      scaffoldLight: Color(0xFFF2F4F5),
      scaffoldDark: Color(0xFF12171A),
    ),
    AppPalette(
      id: 'tema_oscuro',
      name: 'Tema oscuro',
      primary: Color(0xFF0A1426),
      secondary: Color(0xFF12233F),
      accent: Color(0xFFF2C65B),
      button: Color(0xFFA98743),
      highlight: Color(0x44F2C65B),
      text: Color(0xFFEDE6D6),
      selection: Color(0xFFF2C65B),
      scaffoldLight: Color(0xFF101D33),
      scaffoldDark: Color(0xFF060E1C),
    ),
  ];

  static AppPalette current() {
    final s = AppState.instance;
    final base = all.firstWhere((p) => p.id == s.palette, orElse: () => all.first);
    if (s.customColors.isEmpty) return base;
    Color pick(String k, Color fallback) {
      final v = s.customColors[k];
      return v != null ? Color(v) : fallback;
    }
    return AppPalette(
      id: base.id,
      name: base.name,
      primary: pick('primary', base.primary),
      secondary: pick('secondary', base.secondary),
      accent: pick('accent', base.accent),
      button: pick('button', base.button),
      highlight: pick('highlight', base.highlight),
      text: pick('text', base.text),
      selection: pick('selection', base.selection),
      scaffoldLight: base.scaffoldLight,
      scaffoldDark: base.scaffoldDark,
    );
  }
}

class ReaderTextureInfo {
  final String id;
  final String label;
  final String? assetPath;
  final Color fallbackColor;
  final Color textColor;
  final bool isDark;

  const ReaderTextureInfo({
    required this.id,
    required this.label,
    required this.assetPath,
    required this.fallbackColor,
    required this.textColor,
    required this.isDark,
  });
}

class ReaderTextures {
  static const List<ReaderTextureInfo> all = [
    ReaderTextureInfo(
      id: 'parchment',
      label: 'Pergamino envejecido',
      assetPath: 'assets/images/parchment_bg.jpg',
      fallbackColor: Color(0xFFF7F0DE),
      textColor: Color(0xFF231A0F),
      isDark: false,
    ),
    ReaderTextureInfo(
      id: 'antique',
      label: 'Papel antiguo',
      assetPath: 'assets/images/paper_antique.jpg',
      fallbackColor: Color(0xFFEFE3C8),
      textColor: Color(0xFF251C12),
      isDark: false,
    ),
    ReaderTextureInfo(
      id: 'cream',
      label: 'Papel crema',
      assetPath: 'assets/images/paper_cream.jpg',
      fallbackColor: Color(0xFFFAF5E8),
      textColor: Color(0xFF221D15),
      isDark: false,
    ),
    ReaderTextureInfo(
      id: 'soft',
      label: 'Papel suave',
      assetPath: 'assets/images/paper_soft.jpg',
      fallbackColor: Color(0xFFFDFBF7),
      textColor: Color(0xFF1F242B),
      isDark: false,
    ),
    ReaderTextureInfo(
      id: 'classic_book',
      label: 'Libro clásico',
      assetPath: 'assets/images/classic_book_bg.jpg',
      fallbackColor: Color(0xFFE4D3B2),
      textColor: Color(0xFF25190D),
      isDark: false,
    ),
    ReaderTextureInfo(
      id: 'clean',
      label: 'Fondo limpio',
      assetPath: null,
      fallbackColor: Color(0xFFFFFFFF),
      textColor: Color(0xFF1A1F26),
      isDark: false,
    ),
    ReaderTextureInfo(
      id: 'dark',
      label: 'Fondo oscuro',
      assetPath: null,
      fallbackColor: Color(0xFF0A172E),
      textColor: Color(0xFFEDE6D6),
      isDark: true,
    ),
  ];

  static ReaderTextureInfo byId(String id) {
    return all.firstWhere((t) => t.id == id, orElse: () => all.first);
  }
}

class ReaderFonts {
  static const List<Map<String, String>> options = [
    {'id': 'SerifBible', 'label': 'Serif clásica (Libre Baskerville)'},
    {'id': 'serif', 'label': 'Serif elegante'},
    {'id': 'Georgia', 'label': 'Serif tradicional'},
    {'id': 'sans-serif', 'label': 'Sans serif'},
    {'id': 'Roboto', 'label': 'Alta legibilidad'},
  ];
}

ThemeData buildLightTheme() {
  final base = ThemeData(useMaterial3: true);
  final p = AppPalettes.current();
  return base.copyWith(
    scaffoldBackgroundColor: p.scaffoldLight,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.primary,
      primary: p.primary,
      secondary: p.accent,
      surface: Colors.white,
      brightness: Brightness.light,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.primary,
      foregroundColor: p.accent,
      elevation: 0,
      centerTitle: true,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: p.text,
      displayColor: p.text,
    ),
  );
}

ThemeData buildDarkTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.dark);
  final p = AppPalettes.current();
  return base.copyWith(
    scaffoldBackgroundColor: p.scaffoldDark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.accent,
      primary: p.accent,
      secondary: p.accent,
      surface: p.secondary,
      brightness: Brightness.dark,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.primary,
      foregroundColor: p.accent,
      elevation: 0,
      centerTitle: true,
    ),
  );
}
