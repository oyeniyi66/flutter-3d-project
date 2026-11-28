import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Accent colours the user can pick from in Settings.
const accentChoices = <String, Color>{
  'Violet': Color(0xFF7C4DFF),
  'Ocean': Color(0xFF0091EA),
  'Teal': Color(0xFF00897B),
  'Sunset': Color(0xFFFF6D00),
  'Rose': Color(0xFFE91E63),
  'Lime': Color(0xFF7CB342),
};

/// User preferences, persisted between launches.
class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs)
      : _themeMode = ThemeMode.values[
            (_prefs?.getInt(_kTheme) ?? ThemeMode.dark.index)
                .clamp(0, ThemeMode.values.length - 1)],
        _accentName = accentChoices.containsKey(_prefs?.getString(_kAccent))
            ? _prefs!.getString(_kAccent)!
            : accentChoices.keys.first,
        _syncAvatars = _prefs?.getBool(_kSync) ?? false,
        _autoRotateHint = _prefs?.getBool(_kHint) ?? true;

  static const _kTheme = 'themeMode';
  static const _kAccent = 'accent';
  static const _kSync = 'syncAvatars';
  static const _kHint = 'showHint';

  final SharedPreferences? _prefs;

  ThemeMode _themeMode;
  String _accentName;
  bool _syncAvatars;
  bool _autoRotateHint;

  /// Loads saved settings. Falls back to defaults if storage is unavailable.
  static Future<AppSettings> load() async {
    try {
      return AppSettings._(await SharedPreferences.getInstance());
    } catch (_) {
      return AppSettings._(null);
    }
  }

  /// Settings with defaults and no storage, for tests.
  factory AppSettings.inMemory() => AppSettings._(null);

  ThemeMode get themeMode => _themeMode;
  String get accentName => _accentName;
  Color get accent => accentChoices[_accentName]!;

  /// When on, picking an action plays it on both characters at once.
  bool get syncAvatars => _syncAvatars;

  /// Whether to show the "drag to rotate" hint on the stage.
  bool get showHint => _autoRotateHint;

  set themeMode(ThemeMode value) {
    _themeMode = value;
    _prefs?.setInt(_kTheme, value.index);
    notifyListeners();
  }

  set accentName(String value) {
    if (!accentChoices.containsKey(value)) return;
    _accentName = value;
    _prefs?.setString(_kAccent, value);
    notifyListeners();
  }

  set syncAvatars(bool value) {
    _syncAvatars = value;
    _prefs?.setBool(_kSync, value);
    notifyListeners();
  }

  set showHint(bool value) {
    _autoRotateHint = value;
    _prefs?.setBool(_kHint, value);
    notifyListeners();
  }
}

/// Builds the Material 3 theme from the chosen accent.
ThemeData buildTheme(Color seed, Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: BorderSide(color: scheme.outlineVariant),
    ),
  );
}
