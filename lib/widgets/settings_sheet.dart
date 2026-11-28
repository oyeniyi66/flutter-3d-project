import 'package:flutter/material.dart';

import '../settings.dart';

/// Opens the personalisation sheet (theme, accent colour, behaviour).
Future<void> showSettingsSheet(BuildContext context, AppSettings settings) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => ListenableBuilder(
      listenable: settings,
      builder: (context, _) => _SettingsSheet(settings: settings),
    ),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget label(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
          child: Text(text,
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: scheme.onSurfaceVariant)),
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Personalise',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            label('Appearance'),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_rounded),
                      label: Text('System')),
                  ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text('Light')),
                  ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text('Dark')),
                ],
                selected: {settings.themeMode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => settings.themeMode = s.first,
              ),
            ),
            label('Accent colour'),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final entry in accentChoices.entries)
                  _Swatch(
                    name: entry.key,
                    color: entry.value,
                    selected: settings.accentName == entry.key,
                    onTap: () => settings.accentName = entry.key,
                  ),
              ],
            ),
            label('Behaviour'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.link_rounded),
                    title: const Text('Sync avatars'),
                    subtitle:
                        const Text('Play the same action on both at once'),
                    value: settings.syncAvatars,
                    onChanged: (v) => settings.syncAvatars = v,
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.touch_app_rounded),
                    title: const Text('Gesture hint'),
                    subtitle: const Text('Show "drag to rotate" on the stage'),
                    value: settings.showHint,
                    onChanged: (v) => settings.showHint = v,
                  ),
                ],
              ),
            ),
            label('About'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('3D Avatar Studio'),
                subtitle: const Text('Version 2.0.0 · Built with Flutter'),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: '3D Avatar Studio',
                  applicationVersion: '2.0.0',
                  children: const [
                    Text('Animated 3D characters rendered with '
                        'flutter_3d_controller. Models and animations '
                        'from Mixamo.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '$name accent',
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : Colors.transparent,
                  width: 3,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 4),
            Text(name, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
