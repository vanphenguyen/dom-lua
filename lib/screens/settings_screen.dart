import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/ash_painter.dart';

/// Version shown in settings. Keep in step with `version:` in pubspec.yaml.
const appVersion = '1.0.0';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.onLanguage,
  });

  final Store store;
  final ValueChanged<String?> onLanguage;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.store;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: AshPainter(seed: 3131)),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(l.settingsLanguage, style: text.titleMedium),
                const SizedBox(height: 8),
                _LanguagePicker(
                  current: s.language,
                  systemLabel: l.settingsLanguageSystem,
                  onPick: (code) async {
                    await s.setLanguage(code);
                    widget.onLanguage(code);
                    if (mounted) setState(() {});
                  },
                ),
                const SizedBox(height: 22),
                SwitchListTile(
                  key: const Key('sound'),
                  value: s.sound,
                  onChanged: (v) async {
                    await s.setSound(v);
                    if (mounted) setState(() {});
                  },
                  title: Text(l.settingsSound, style: text.bodyLarge),
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  key: const Key('haptics'),
                  value: s.haptics,
                  onChanged: (v) async {
                    await s.setHaptics(v);
                    if (mounted) setState(() {});
                  },
                  title: Text(l.settingsHaptics, style: text.bodyLarge),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 14),
                Text(l.settingsAbout, style: text.titleMedium),
                const SizedBox(height: 6),
                Text(l.settingsVersion(appVersion), style: text.bodyMedium),
                const SizedBox(height: 10),
                Text(l.settingsOffline, style: text.bodySmall),
                const SizedBox(height: 8),
                Text(l.settingsDataNote, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({
    required this.current,
    required this.systemLabel,
    required this.onPick,
  });

  /// null means "same as the phone".
  final String? current;
  final String systemLabel;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final options = <(String?, String)>[
      (null, systemLabel),
      ('vi', 'Tiếng Việt'),
      ('en', 'English'),
    ];
    return Column(
      children: [
        for (final (code, label) in options)
          GestureDetector(
            key: Key('lang-${code ?? 'system'}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onPick(code),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: current == code
                    ? Ash.cellOpen.withValues(alpha: 0.9)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: current == code ? Ash.ember : Ash.grain,
                  width: current == code ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  if (current == code)
                    const Icon(Icons.check_rounded,
                        color: Ash.ember, size: 20),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
