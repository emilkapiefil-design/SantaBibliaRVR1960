import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/app_state.dart';
import '../services/bible_versions_service.dart';
import '../services/notification_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';

class LanguageVersionsScreen extends StatefulWidget {
  const LanguageVersionsScreen({super.key});
  @override
  State<LanguageVersionsScreen> createState() => _LanguageVersionsScreenState();
}

class _LanguageVersionsScreenState extends State<LanguageVersionsScreen> {
  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(
        title: Text(AppStrings.t('language_and_bible'), style: const TextStyle(fontFamily: 'SerifBible', fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle(AppStrings.t('ui_language_section'), pal),
          Card(
            color: dark ? pal.secondary : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: pal.accent.withValues(alpha: 0.45)),
            ),
            child: RadioGroup<String>(
              groupValue: s.uiLanguage,
              onChanged: (val) async {
                if (val == null) return;
                await s.setUiLanguage(val);
                const langToBible = {
                  'es': 'rvr1960',
                  'en': 'kjv',
                  'pt': 'pt_aa',
                  'fr': 'fr_apee',
                };
                final targetBible = langToBible[val];
                if (targetBible != null) {
                  await s.setBibleVersion(targetBible);
                }
                await TtsService.instance.syncWithLanguageCode(val);
                await NotificationService.instance.rescheduleAll();
                if (mounted) setState(() {});
              },
              child: Column(
                children: AppStrings.languageNames.entries.map((entry) {
                  final selected = s.uiLanguage == entry.key;
                  return RadioListTile<String>(
                    value: entry.key,
                    activeColor: pal.accent,
                    title: Text(entry.value, style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                    subtitle: Text(entry.key.toUpperCase(), style: const TextStyle(fontSize: 12)),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _sectionTitle(AppStrings.t('bible_version_section'), pal),
          for (final v in BibleVersionsService.catalog)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: dark ? pal.secondary : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: (v.isInstalled && s.bibleVersion == v.id)
                      ? pal.accent
                      : pal.accent.withValues(alpha: 0.35),
                  width: (v.isInstalled && s.bibleVersion == v.id) ? 1.8 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${v.name} (${v.shortCode})',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: v.isInstalled ? Colors.green.withValues(alpha: 0.16) : Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          v.isInstalled ? AppStrings.t('installed') : AppStrings.t('not_installed'),
                          style: TextStyle(
                            color: v.isInstalled ? Colors.green.shade700 : Colors.orange.shade800,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${v.languageName} • ${v.isInstalled ? '${(v.sizeKb / 1024).toStringAsFixed(1)} MB • ${AppStrings.t('offline_ready')}' : AppStrings.t('not_installed')}',
                    style: TextStyle(fontSize: 12.5, color: pal.button, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(v.licenseNote, style: TextStyle(fontSize: 12, color: dark ? Colors.white70 : Colors.black54)),
                  const SizedBox(height: 8),
                  if (v.isInstalled)
                    Row(
                      children: [
                        if (s.bibleVersion == v.id)
                          Chip(
                            label: Text(AppStrings.t('default_label'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            backgroundColor: pal.accent.withValues(alpha: 0.35),
                          )
                        else
                          ElevatedButton(
                            onPressed: () async {
                              await s.setBibleVersion(v.id);
                              await TtsService.instance.syncWithLanguageCode(v.languageCode);
                              if (mounted) setState(() {});
                            },
                            child: Text(AppStrings.t('default_label')),
                          ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text, AppPalette pal) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: TextStyle(color: pal.button, fontWeight: FontWeight.w800, fontSize: 12.5, letterSpacing: 1.1),
      ),
    );
  }
}
