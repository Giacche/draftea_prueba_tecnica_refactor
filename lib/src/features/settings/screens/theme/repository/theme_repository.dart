import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/config/observability/error_reporter.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/models/app_theme_mode.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/use_case/theme_use_case.dart';

const _themeModeKey = 'theme_mode';

@LazySingleton(as: ThemeUseCase)
class ThemeRepository implements ThemeUseCase {
  const new(this._db, this._reporter);

  final AppDatabase _db;
  final ErrorReporter _reporter;

  @override
  Future<AppThemeMode> getThemeMode() async {
    try {
      final row = await (_db.select(
        _db.settings,
      )..where((t) => t.key.equals(_themeModeKey))).getSingleOrNull();
      return AppThemeMode.values.firstWhere(
        (mode) => mode.name == row?.value,
        orElse: () => AppThemeMode.system,
      );
    } on Object catch (e, st) {
      _reporter.report('Settings - read theme', e, st);
      return AppThemeMode.system;
    }
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) async {
    try {
      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(key: _themeModeKey, value: mode.name),
          );
    } on Object catch (e, st) {
      _reporter.report('Settings - save theme', e, st);
    }
  }
}
