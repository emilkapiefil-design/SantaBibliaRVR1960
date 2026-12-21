import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import 'appearance_screen.dart';
import 'games_screen.dart';
import 'history_screen.dart';
import 'language_versions_screen.dart';
import 'notes_screen.dart';
import 'plan_screen.dart';
import 'reading_progress_screen.dart';
import 'settings_screen.dart';
import 'voice_settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('more_title'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(context, pal, dark, Icons.settings_rounded, AppStrings.t('settings'), AppStrings.t('settings_sub'), const SettingsScreen()),
          _tile(context, pal, dark, Icons.translate_rounded, AppStrings.t('language_and_bible'), AppStrings.t('language_and_bible_sub'), const LanguageVersionsScreen()),
          _tile(context, pal, dark, Icons.palette_rounded, AppStrings.t('customize_appearance'), AppStrings.t('customize_appearance_sub'), const AppearanceScreen()),
          _tile(context, pal, dark, Icons.record_voice_over_rounded, AppStrings.t('voice_audio_settings'), AppStrings.t('voice_audio_settings_sub'), const VoiceSettingsScreen()),
          _tile(context, pal, dark, Icons.videogame_asset_rounded, AppStrings.t('bible_games'), AppStrings.t('games_sub'), const GamesScreen()),
          _tile(context, pal, dark, Icons.event_note_rounded, AppStrings.t('reading_plan'), AppStrings.t('plan_sub'), const PlanScreen()),
          _tile(context, pal, dark, Icons.checklist_rounded, AppStrings.t('book_progress'), AppStrings.t('book_progress_sub'), const ReadingProgressScreen()),
          _tile(context, pal, dark, Icons.note_alt_outlined, AppStrings.t('notes'), AppStrings.t('notes_sub'), const NotesScreen()),
          _tile(context, pal, dark, Icons.history_rounded, AppStrings.t('history'), AppStrings.t('history_sub'), const HistoryScreen()),
          _tile(context, pal, dark, Icons.help_outline_rounded, AppStrings.t('help'), AppStrings.t('help_sub'), const HelpScreen()),
          _tile(context, pal, dark, Icons.info_outline_rounded, AppStrings.t('about'), AppStrings.t('about_sub'), const AboutBibleScreen()),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, AppPalette pal, bool dark, IconData icon, String title, String sub, Widget page) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: dark ? pal.secondary : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.accent.withValues(alpha: 0.4)),
      ),
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: pal.accent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: pal.button),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(sub, style: const TextStyle(fontSize: 12)),
        trailing: Icon(Icons.chevron_right_rounded, color: pal.button),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('help'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(title: Text(AppStrings.t('help_offline_title')), subtitle: Text(AppStrings.t('help_offline_desc'))),
          ListTile(title: Text(AppStrings.t('help_audio_title')), subtitle: Text(AppStrings.t('help_audio_desc'))),
          ListTile(title: Text(AppStrings.t('help_longpress_title')), subtitle: Text(AppStrings.t('help_longpress_desc'))),
        ],
      ),
    );
  }
}

class AboutBibleScreen extends StatelessWidget {
  const AboutBibleScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('about'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _block(dark, pal, AppStrings.t('app_full_title'), AppStrings.t('about_desc')),
          _block(dark, pal, AppStrings.t('privacy'), AppStrings.t('privacy_desc')),
          _block(dark, pal, AppStrings.t('legal_info_title'), AppStrings.t('legal_info_desc')),
          _block(dark, pal, AppStrings.t('licenses'), AppStrings.t('licenses_desc')),
        ],
      ),
    );
  }

  Widget _block(bool dark, AppPalette pal, String t, String b) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: pal.accent.withValues(alpha: 0.4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: TextStyle(fontWeight: FontWeight.w800, color: pal.button)),
          const SizedBox(height: 8),
          Text(b, style: const TextStyle(height: 1.45)),
        ]),
      );
}
