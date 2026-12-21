import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/app_state.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';

class VoiceSettingsScreen extends StatefulWidget {
  const VoiceSettingsScreen({super.key});
  @override
  State<VoiceSettingsScreen> createState() => _VoiceSettingsScreenState();
}

class _VoiceSettingsScreenState extends State<VoiceSettingsScreen> {
  final TtsService _tts = TtsService.instance;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tts.addListener(_onUpdate);
    _load();
  }

  @override
  void dispose() {
    _tts.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    await _tts.init();
    await _tts.refreshCapabilities();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;

    final selectedEngine = (s.ttsEngine != null && _tts.engines.contains(s.ttsEngine))
        ? s.ttsEngine
        : (_tts.defaultEngine != null && _tts.engines.contains(_tts.defaultEngine) ? _tts.defaultEngine : null);

    final selectedLang = (s.ttsLanguage != null && _tts.languages.contains(s.ttsLanguage)) ? s.ttsLanguage : null;

    final voiceItems = _tts.voices;
    final selectedVoiceName = (s.ttsVoiceName != null && voiceItems.any((v) => '${v['name']}' == s.ttsVoiceName))
        ? s.ttsVoiceName
        : null;

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(
        title: Text(AppStrings.t('voice_audio_settings'), style: const TextStyle(fontFamily: 'SerifBible', fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: pal.accent))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_tts.lastError != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                    child: Text('Error TTS: ${_tts.lastError}', style: const TextStyle(color: Colors.redAccent)),
                  ),
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
                  _card(dark, pal, [
                    Text(AppStrings.t('tts_engine'), style: TextStyle(fontWeight: FontWeight.w800, color: pal.button)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      key: ValueKey('tts_engine_$selectedEngine'),
                      initialValue: selectedEngine,
                      items: _tts.engines.map((e) => DropdownMenuItem(value: '$e', child: Text('$e', overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) async {
                        if (v != null) await _tts.setEngine(v);
                      },
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 6),
                    Text('Motores reales detectados: ${_tts.engines.length}. Predeterminado: ${_tts.defaultEngine ?? 'Sistema'}', style: TextStyle(fontSize: 12, color: dark ? Colors.white70 : Colors.black54)),
                  ])
                else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
                  _card(dark, pal, [
                    Text(AppStrings.t('tts_engine'), style: TextStyle(fontWeight: FontWeight.w800, color: pal.button)),
                    const SizedBox(height: 4),
                    Text(
                      'AVSpeechSynthesizer (iOS)',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: dark ? Colors.white : pal.text),
                    ),
                  ]),
                _card(dark, pal, [
                  Text(AppStrings.t('voice_language'), style: TextStyle(fontWeight: FontWeight.w800, color: pal.button)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    key: ValueKey('tts_lang_$selectedLang'),
                    initialValue: selectedLang,
                    items: _tts.languages.map((e) => DropdownMenuItem(value: '$e', child: Text('$e'))).toList(),
                    onChanged: (v) async {
                      if (v != null) await _tts.setLanguage(v);
                    },
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 6),
                  Text('Idiomas detectados: ${_tts.languages.length}. Se ajusta al idioma de la Biblia seleccionada (RVR1960: Español).', style: TextStyle(fontSize: 12, color: dark ? Colors.white70 : Colors.black54)),
                ]),
                _card(dark, pal, [
                  Text(AppStrings.t('voice_select'), style: TextStyle(fontWeight: FontWeight.w800, color: pal.button)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    key: ValueKey('tts_voice_$selectedVoiceName'),
                    initialValue: selectedVoiceName,
                    isExpanded: true,
                    items: voiceItems.map((m) {
                      final name = '${m['name'] ?? ''}';
                      final locale = '${m['locale'] ?? ''}';
                      final net = m['network_required'] == true || m['features']?.toString().contains('network') == true;
                      return DropdownMenuItem(
                        value: name,
                        child: Text('$name ($locale)${net ? ' [Red]' : ' [Offline]'}', overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (name) async {
                      if (name == null) return;
                      final match = voiceItems.firstWhere((m) => '${m['name']}' == name, orElse: () => {});
                      if (match.isNotEmpty) {
                        await _tts.setVoice('${match['name']}', '${match['locale'] ?? ''}');
                      }
                    },
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 6),
                  Text('Voces reales detectadas en el dispositivo: ${voiceItems.length}.', style: TextStyle(fontSize: 12, color: dark ? Colors.white70 : Colors.black54)),
                ]),
                _card(dark, pal, [
                  Text('${AppStrings.t('speed')}: ${s.ttsRate.toStringAsFixed(2)}'),
                  Slider(value: s.ttsRate, min: 0.2, max: 0.9, divisions: 14, activeColor: pal.accent, onChanged: (v) => s.setTtsRate(v)),
                  Text('${AppStrings.t('pitch')}: ${s.ttsPitch.toStringAsFixed(2)}'),
                  Slider(value: s.ttsPitch, min: 0.7, max: 1.3, divisions: 12, activeColor: pal.accent, onChanged: (v) => s.setTtsPitch(v)),
                  Text('${AppStrings.t('volume')}: ${(s.ttsVolume * 100).round()}%'),
                  Slider(value: s.ttsVolume, min: 0.1, max: 1.0, divisions: 9, activeColor: pal.accent, onChanged: (v) => s.setTtsVolume(v)),
                  Text('${AppStrings.t('pause_verses')}: ${s.pauseBetweenVersesMs} ms'),
                  Slider(value: s.pauseBetweenVersesMs.toDouble(), min: 0, max: 2000, divisions: 8, activeColor: pal.accent, onChanged: (v) => s.setPauseBetweenVersesMs(v.round())),
                  Text('${AppStrings.t('pause_chapters')}: ${s.pauseBetweenChaptersMs} ms'),
                  Slider(value: s.pauseBetweenChaptersMs.toDouble(), min: 0, max: 3000, divisions: 6, activeColor: pal.accent, onChanged: (v) => s.setPauseBetweenChaptersMs(v.round())),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: s.continuousReading,
                    activeThumbColor: pal.accent,
                    title: Text(AppStrings.t('continuous_reading')),
                    onChanged: (v) => s.setContinuousReading(v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: s.backgroundAudio,
                    activeThumbColor: pal.accent,
                    title: Text(AppStrings.t('background_audio')),
                    onChanged: (v) => s.setBackgroundAudio(v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: s.resumeLastPosition,
                    activeThumbColor: pal.accent,
                    title: Text(AppStrings.t('resume_last_pos')),
                    onChanged: (v) => s.setResumeLastPosition(v),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pal.accent,
                        foregroundColor: pal.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => _tts.isTesting ? _tts.stop() : _tts.testVoice(),
                      icon: Icon(_tts.isTesting ? Icons.stop_rounded : Icons.volume_up_rounded),
                      label: Text(_tts.isTesting ? AppStrings.t('stop_test') : AppStrings.t('test_voice'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await s.resetAudioDefaults();
                        if (mounted) {
                          messenger.showSnackBar(SnackBar(content: Text(AppStrings.t('voice_restored'))));
                        }
                      },
                      child: Text(AppStrings.t('restore_voice')),
                    ),
                  ),
                ]),
              ],
            ),
    );
  }

  Widget _card(bool dark, AppPalette pal, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dark ? pal.secondary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: pal.accent.withValues(alpha: 0.4)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}
