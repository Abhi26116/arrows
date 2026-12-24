import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import 'game_themes.dart';

class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  GameTheme _theme = GameThemes.midnight;

  GameTheme get theme => _theme;
  GameTheme get palette => _theme;

  /// Free themes always; the rest with the theme pack, which opens every one.
  /// Without it, a theme with a price once it is paid for in coins, and a
  /// premium one during a rewarded day's trial.
  bool canUse(GameTheme theme) =>
      (!theme.premium && theme.price == 0) ||
      AppStore.instance.themePackOwned ||
      AppStore.instance.ownsTheme(theme.id) ||
      AppStore.instance.themeTrialActive(theme.id);

  /// Also the place a finished trial ends: the saved premium theme is only
  /// honoured while it can still be used.
  Future<void> load() async {
    final candidate = GameThemes.byId(AppStore.instance.themeId);
    _theme = canUse(candidate) ? candidate : GameThemes.midnight;
    notifyListeners();
  }

  Future<void> setTheme(String id) async {
    final candidate = GameThemes.byId(id);
    if (!canUse(candidate)) return;
    await AppStore.instance.setThemeId(id);
    _theme = candidate;
    notifyListeners();
  }
}
