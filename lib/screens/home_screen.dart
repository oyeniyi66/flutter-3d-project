import 'package:flutter/material.dart';

import '../models/avatar.dart';
import '../settings.dart';
import '../widgets/avatar_stage.dart';
import '../widgets/settings_sheet.dart';

/// Main screen: one avatar at a time on phones, both side by side on wide
/// screens.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _wideBreakpoint = 760.0;

  final _actions = {
    AvatarKind.male: AvatarAction.standing,
    AvatarKind.female: AvatarAction.standing,
  };
  AvatarKind _selected = AvatarKind.male;

  void _setAction(AvatarKind kind, AvatarAction action) {
    setState(() {
      if (widget.settings.syncAvatars) {
        for (final k in AvatarKind.values) {
          _actions[k] = action;
        }
      } else {
        _actions[kind] = action;
      }
    });
  }

  void _resetAll() {
    setState(() {
      for (final k in AvatarKind.values) {
        _actions[k] = AvatarAction.standing;
      }
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('Both avatars are back to idle'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ));
  }

  Widget _stage(AvatarKind kind) => AvatarStage(
        key: ValueKey(kind),
        kind: kind,
        action: _actions[kind]!,
        showHint: widget.settings.showHint,
        onAction: (a) => _setAction(kind, a),
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = widget.settings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [scheme.primary, scheme.tertiary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('3D',
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  )),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Text('Avatar Studio', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Reset both avatars',
            onPressed: _resetAll,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            onPressed: () => settings.themeMode =
                isDark ? ThemeMode.light : ThemeMode.dark,
            icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => showSettingsSheet(context, settings),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= _wideBreakpoint) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Row(
                  children: [
                    Expanded(child: _stage(AvatarKind.male)),
                    const SizedBox(width: 16),
                    Expanded(child: _stage(AvatarKind.female)),
                  ],
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<AvatarKind>(
                      segments: [
                        for (final k in AvatarKind.values)
                          ButtonSegment(
                            value: k,
                            icon: Icon(k.icon),
                            label: Text(k.label),
                          ),
                      ],
                      selected: {_selected},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) =>
                          setState(() => _selected = s.first),
                    ),
                  ),
                  if (settings.syncAvatars)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Icon(Icons.link_rounded,
                              size: 16, color: scheme.primary),
                          const SizedBox(width: 6),
                          Text('Sync is on: actions apply to both avatars',
                              style: TextStyle(
                                  fontSize: 12, color: scheme.primary)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Expanded(child: _stage(_selected)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
