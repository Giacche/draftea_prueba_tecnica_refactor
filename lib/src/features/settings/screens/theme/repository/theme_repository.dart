import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/config/observability/error_reporter.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/models/app_theme_mode.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/repository/theme_local_data_source.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/use_case/theme_use_case.dart';
import 'package:pokedex_app/src/shared/error/exceptions.dart';

const _themeModeKey = 'theme_mode';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  const new(this._local, this._reporter);

  final SettingsLocalDataSource _local;
  final ErrorReporter _reporter;

  @override
  Future<AppThemeMode> getThemeMode() async {
    try {
      final stored = await _local.read(_themeModeKey);
      return AppThemeMode.values.firstWhere(
        (mode) => mode.name == stored,
        orElse: () => AppThemeMode.system,
      );
    } on AppException catch (e, st) {
      _reporter.report('Settings - read theme', e, st);
      return AppThemeMode.system;
    }
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) async {
    try {
      await _local.write(_themeModeKey, mode.name);
    } on AppException catch (e, st) {
      _reporter.report('Settings - save theme', e, st);
    }
  }
}
