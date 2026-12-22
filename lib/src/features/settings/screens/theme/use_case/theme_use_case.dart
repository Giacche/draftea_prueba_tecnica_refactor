import 'package:pokedex_app/src/features/settings/screens/theme/models/app_theme_mode.dart';

abstract class ThemeUseCase {
  /// [AppThemeMode.system] when nothing was saved or it cannot be read.
  Future<AppThemeMode> getThemeMode();

  Future<void> setThemeMode(AppThemeMode mode);
}
