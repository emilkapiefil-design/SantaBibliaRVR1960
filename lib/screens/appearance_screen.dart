import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});
  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  static const List<Color> _swatchColors = [
    Color(0xFF071D49),
    Color(0xFF0B2860),
    Color(0xFF1261B5),
    Color(0xFFF2C65B),
    Color(0xFFA98743),
    Color(0xFF5C4224),
    Color(0xFF253B28),
    Color(0xFF4A1525),
    Color(0xFF263238),
    Color(0xFF2A241A),
    Color(0xFFEDE6D6),
    Color(0xFFFFFFFF),
  ];

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(
        title: Text(AppStrings.t('customize_appearance'), style: const TextStyle(fontFamily: 'SerifBible', fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(AppStrings.t('appearance_mode'), pal),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'light', label: Text(AppStrings.t('mode_light'))),
              ButtonSegment(value: 'dark', label: Text(AppStrings.t('mode_dark'))),
              ButtonSegment(value: 'system', label: Text(AppStrings.t('mode_system'))),
            ],
            selected: {s.themeMode},
            onSelectionChanged: (v) async {
              await s.setThemeMode(v.first);
              setState(() {});
            },
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: pal.accent,
              selectedForegroundColor: pal.primary,
            ),
          ),

          const SizedBox(height: 18),
          _section(AppStrings.t('color_palettes'), pal),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AppPalettes.all.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final p = AppPalettes.all[i];
                final sel = s.palette == p.id;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    await s.setPalette(p.id);
                    await s.clearCustomColors();
                    setState(() {});
                  },
                  child: Container(
                    width: 128,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: dark ? pal.secondary : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: sel ? pal.accent : Colors.grey.withValues(alpha: 0.35), width: sel ? 2.4 : 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _dot(p.primary),
                            _dot(p.secondary),
                            _dot(p.accent),
                            _dot(p.button),
                          ],
                        ),
                        const Spacer(),
                        Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: sel ? FontWeight.w800 : FontWeight.w600)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),
          _section(AppStrings.t('custom_colors'), pal),
          Card(
            color: dark ? pal.secondary : Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _colorRow('Color principal', 'primary', pal.primary),
                  _colorRow('Color secundario', 'secondary', pal.secondary),
                  _colorRow('Color de acento', 'accent', pal.accent),
                  _colorRow('Color de botones', 'button', pal.button),
                  _colorRow('Color de resaltado', 'highlight', pal.highlight),
                  _colorRow('Color de texto', 'text', pal.text),
                  _colorRow('Color de selección', 'selection', pal.selection),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () async {
                        await s.clearCustomColors();
                        setState(() {});
                      },
                      child: const Text('Restaurar colores de paleta'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          _section(AppStrings.t('reader_textures'), pal),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ReaderTextures.all.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final t = ReaderTextures.all[i];
                final sel = s.readerTexture == t.id;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    await s.setReaderTexture(t.id);
                    setState(() {});
                  },
                  child: Container(
                    width: 108,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: sel ? pal.accent : Colors.grey.withValues(alpha: 0.4), width: sel ? 2.5 : 1),
                      color: t.fallbackColor,
                      image: t.assetPath != null
                          ? DecorationImage(image: AssetImage(t.assetPath!), fit: BoxFit.cover)
                          : null,
                    ),
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                      ),
                      child: Text(
                        t.label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),
          _section(AppStrings.t('typography'), pal),
          DropdownButtonFormField<String>(
            initialValue: s.fontFamily,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: ReaderFonts.options
                .map((f) => DropdownMenuItem(value: f['id'], child: Text(f['label']!, style: TextStyle(fontFamily: f['id']))))
                .toList(),
            onChanged: (v) async {
              if (v == null) return;
              await s.setFontFamily(v);
              setState(() {});
            },
          ),
          const SizedBox(height: 12),
          _slider(AppStrings.t('font_size'), s.fontSize, 14, 34, 10, '${s.fontSize.round()}', (v) => s.setFontSize(v), pal),
          _slider(AppStrings.t('line_height'), s.lineHeight, 1.2, 2.2, 10, s.lineHeight.toStringAsFixed(2), (v) => s.setLineHeight(v), pal),
          _slider(AppStrings.t('verse_spacing'), s.verseSpacing, 2, 26, 12, '${s.verseSpacing.round()}', (v) => s.setVerseSpacing(v), pal),
          _slider(AppStrings.t('side_margins'), s.sideMargin, 8, 36, 14, '${s.sideMargin.round()}', (v) => s.setSideMargin(v), pal),
          _slider(AppStrings.t('paragraph_spacing'), s.paragraphSpacing, 0, 24, 12, '${s.paragraphSpacing.round()}', (v) => s.setParagraphSpacing(v), pal),

          SwitchListTile(
            value: s.showVerseNumbers,
            activeThumbColor: pal.accent,
            title: Text(AppStrings.t('show_verse_numbers')),
            onChanged: (v) async {
              await s.setShowVerseNumbers(v);
              setState(() {});
            },
          ),
          if (s.showVerseNumbers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'plain', label: Text('Normal')),
                  ButtonSegment(value: 'superscript', label: Text('Superíndice')),
                  ButtonSegment(value: 'badge', label: Text('Etiqueta')),
                ],
                selected: {s.verseNumStyle},
                onSelectionChanged: (v) async {
                  await s.setVerseNumStyle(v.first);
                  setState(() {});
                },
              ),
            ),
          SwitchListTile(
            value: s.autoScroll,
            activeThumbColor: pal.accent,
            title: Text(AppStrings.t('auto_scroll')),
            onChanged: (v) async {
              await s.setAutoScroll(v);
              setState(() {});
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: pal.accent,
              foregroundColor: pal.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await s.resetThemeDefaults();
              if (mounted) {
                messenger.showSnackBar(SnackBar(content: Text(AppStrings.t('theme_restored'))));
                setState(() {});
              }
            },
            icon: const Icon(Icons.restore_rounded),
            label: Text(AppStrings.t('restore_theme'), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color c) => Container(
        width: 22,
        height: 22,
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: Colors.black26)),
      );

  Widget _colorRow(String label, String key, Color current) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
      trailing: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(color: current, shape: BoxShape.circle, border: Border.all(color: Colors.black38)),
      ),
      onTap: () => _pickColor(label, key),
    );
  }

  void _pickColor(String title, String key) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _swatchColors.map((c) {
            return InkWell(
              onTap: () async {
                final argb = key == 'highlight' ? c.withValues(alpha: 0.38).toARGB32() : c.toARGB32();
                await AppState.instance.setCustomColor(key, argb);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) setState(() {});
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: Colors.black38)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _slider(String label, double val, double min, double max, int div, String display, Future<void> Function(double) onChanged, AppPalette pal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: $display', style: const TextStyle(fontWeight: FontWeight.w600)),
        Slider(
          value: val.clamp(min, max),
          min: min,
          max: max,
          divisions: div,
          activeColor: pal.accent,
          onChanged: (v) async {
            await onChanged(v);
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _section(String t, AppPalette pal) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t.toUpperCase(), style: TextStyle(color: pal.button, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.1)),
      );
}
