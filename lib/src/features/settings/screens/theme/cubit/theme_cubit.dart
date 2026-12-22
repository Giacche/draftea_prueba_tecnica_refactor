import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/models/app_theme_mode.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/use_case/theme_use_case.dart';

@lazySingleton
class ThemeCubit extends Cubit<AppThemeMode> {
  new(this._useCase) : super(AppThemeMode.system);

  final ThemeUseCase _useCase;

  Future<void> load() async {
    final mode = await _useCase.getThemeMode();
    if (!isClosed) emit(mode);
  }

  /// Applies the change right away and persists it in the background.
  Future<void> select(AppThemeMode mode) async {
    emit(mode);
    await _useCase.setThemeMode(mode);
  }
}
