import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/app_state.dart';
import '../services/bible_versions_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import 'appearance_screen.dart';
import 'language_versions_screen.dart';
import 'voice_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final activeBible = BibleVersionsService.instance.byId(s.bibleVersion);

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(
        title: Text(AppStrings.t('settings'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(
            context,
            dark,
            pal,
            Icons.translate_rounded,
            AppStrings.t('language_and_bible'),
            '${AppStrings.languageNames[s.uiLanguage] ?? 'Español'} • ${activeBible.shortCode}',
            const LanguageVersionsScreen(),
          ),
          _tile(
            context,
            dark,
            pal,
            Icons.palette_rounded,
            AppStrings.t('customize_appearance'),
            AppStrings.t('customize_appearance_sub'),
            const AppearanceScreen(),
          ),
          _tile(
            context,
            dark,
            pal,
            Icons.record_voice_over_rounded,
            AppStrings.t('voice_audio_settings'),
            AppStrings.t('voice_audio_settings_sub'),
            const VoiceSettingsScreen(),
          ),
          const Divider(height: 28),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(AppStrings.t('daily_notifications'), style: TextStyle(color: pal.button, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.1)),
          ),
          SwitchListTile(
            value: s.notifMorning,
            activeThumbColor: pal.accent,
            title: Text(AppStrings.t('notif_morning_label')),
            onChanged: (v) async {
              await s.setNotifMorning(v);
              await NotificationService.instance.rescheduleAll();
              if (mounted) setState(() {});
            },
          ),
          SwitchListTile(
            value: s.notifAfternoon,
            activeThumbColor: pal.accent,
            title: Text(AppStrings.t('notif_afternoon_label')),
            onChanged: (v) async {
              await s.setNotifAfternoon(v);
              await NotificationService.instance.rescheduleAll();
              if (mounted) setState(() {});
            },
          ),
          SwitchListTile(
            value: s.notifNight,
            activeThumbColor: pal.accent,
            title: Text(AppStrings.t('notif_night_label')),
            onChanged: (v) async {
              await s.setNotifNight(v);
              await NotificationService.instance.rescheduleAll();
              if (mounted) setState(() {});
            },
          ),
          OutlinedButton.icon(
            onPressed: () async {
              await NotificationService.instance.showTestNow();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.t('test_notif_sent'))));
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(AppStrings.t('test_notif_now')),
          ),
          const Divider(height: 28),
          ListTile(
            leading: Icon(Icons.menu_book_rounded, color: pal.button),
            title: Text(AppStrings.t('bible_version')),
            subtitle: Text('${activeBible.name} (${activeBible.shortCode})'),
          ),
          ListTile(
            leading: Icon(Icons.offline_pin_outlined, color: pal.button),
            title: Text(AppStrings.t('offline_operation')),
            subtitle: Text(AppStrings.t('offline_operation_sub')),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, bool dark, AppPalette pal, IconData icon, String title, String sub, Widget page) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: dark ? pal.secondary : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.accent.withValues(alpha: 0.45)),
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
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) {
          if (mounted) setState(() {});
        }),
      ),
    );
  }
}
