import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/cubit/theme_cubit.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/models/app_theme_mode.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/repository/theme_repository.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/use_case/theme_use_case.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/widgets/theme_menu.dart';

import '../../../../../helpers/breakable_database.dart';
import '../../../../../helpers/fake_http.dart';
import '../../../../../helpers/fakes.dart';
import '../../../../../helpers/pump_app.dart';

class _MockRepository extends Mock implements ThemeUseCase;

void main() {
  group('ThemeRepository', () {
    late BreakableDatabase broken;
    late RecordingReporter reporter;
    late ThemeRepository repository;

    setUp(() {
      broken = BreakableDatabase();
      reporter = RecordingReporter();
      repository = ThemeRepository(broken.db, reporter);
    });

    tearDown(() => broken.db.close());

    test('defaults to the system theme when nothing is saved', () async {
      expect(await repository.getThemeMode(), AppThemeMode.system);
    });

    test('ignores an unknown stored value', () async {
      await broken.db
          .into(broken.db.settings)
          .insert(SettingsCompanion.insert(key: 'theme_mode', value: 'sepia'));

      expect(await repository.getThemeMode(), AppThemeMode.system);
    });

    test('writes the mode by name and reads it back', () async {
      await repository.setThemeMode(AppThemeMode.light);
      expect(await repository.getThemeMode(), AppThemeMode.light);

      await repository.setThemeMode(AppThemeMode.dark);
      expect(await repository.getThemeMode(), AppThemeMode.dark);
    });

    test('falls back to system and reports when storage fails', () async {
      broken.breakIt();

      expect(await repository.getThemeMode(), AppThemeMode.system);
      await repository.setThemeMode(AppThemeMode.dark);

      expect(reporter.contexts, [
        'Settings - read theme',
        'Settings - save theme',
      ]);
    });
  });

  group('ThemeCubit', () {
    late _MockRepository repository;
    late ThemeCubit cubit;

    setUpAll(() => registerFallbackValue(AppThemeMode.system));

    setUp(() {
      repository = _MockRepository();
      when(() => repository.setThemeMode(any())).thenAnswer((_) async {
        return;
      });
      cubit = ThemeCubit(repository);
    });

    tearDown(() => cubit.close());

    test('starts on system and loads the saved mode', () async {
      expect(cubit.state, AppThemeMode.system);
      when(() => repository.getThemeMode())
          .thenAnswer((_) async => AppThemeMode.dark);

      await cubit.load();

      expect(cubit.state, AppThemeMode.dark);
    });

    test('select applies the mode and persists it', () async {
      await cubit.select(AppThemeMode.light);

      expect(cubit.state, AppThemeMode.light);
      verify(() => repository.setThemeMode(AppThemeMode.light)).called(1);
    });
  });

  group('ThemeMenu', () {
    testWidgets('lists the three modes and selects one', (tester) async {
      final theme = FakeThemeCubit();
      await pumpApp(
        tester,
        const Scaffold(body: ThemeMenu()),
        list: FakePokemonListCubit(),
        themeCubit: theme,
      );

      await tester.tap(find.byTooltip('Theme'));
      await tester.pumpAndSettle();

      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(theme.selected, [AppThemeMode.dark]);
    });
  });
}
