# Reglas de código

## Formato y lints
- Trailing commas; líneas ≤ 80 columnas; `const` donde se pueda.
- Imports absolutos `package:pokedex_app/...`, ordenados, sin imports sin usar.
- `flutter analyze` sin warnings (`very_good_analysis`).
- Usar siempre `flutter` (no `dart` suelto). Tras cambiar modelos, states o DI: `flutter pub run build_runner build --delete-conflicting-outputs`. No editar `*.g.dart`.

## Arquitectura
- Estructura: `lib/src/features/{feature}/screens/{screen}/{models,cubit,use_case,repository,view,widgets}`; lo compartido entre pantallas va en `flow_state/`, `models/`, `widgets/` y `utils/` de la feature, y lo transversal en `lib/src/{config,shared,utils,widgets}`. Las rutas de cada feature viven en `navigation/`.
- Flujo: `View → Cubit → UseCase (abstracta) → Repository (la implementa) → ApiClient (Dio) | AppDatabase (Drift)`. Solo dependencias hacia abajo; la vista nunca llama a un repositorio ni a Dio.
- El repositorio se registra con `@LazySingleton(as: XUseCase)` y es el único que conoce `ApiClient` y la base.
- `ApiClient` nunca lanza: devuelve `Result<T>` con un `Failure`. El repositorio es el único con `try/catch` sobre Drift; hacia arriba solo `Result<T>`.
- Prohibido `catch (_)`; todo error se reporta (`ErrorReporter`) o se propaga tipado.
- Una clase por archivo; modelos `*_model.dart` con `json_serializable` (`fromJson`/`toJson`, y `fromApi` si el JSON de la API es anidado), estados `*_state.dart`.

## Estado y UI
- Estado inmutable con `Equatable` y `copyWith` (los estados con variantes son `sealed`); el Cubit es la única vía de mutación.
- Sin `setState` ni estado local en pantallas (excepción: controllers con `dispose`).
- Widgets sin lógica: los callbacks delegan al Cubit.
- Siempre loading (skeleton), error (con retry) y empty.
- Sin strings (l10n), colores ni spacing hardcodeados: tokens de `config/theme` y `Theme.of(context)`.
- Cubits: chequear `isClosed` antes de `emit`; evitar requests duplicados.

## Testing
- Espejo de `lib/src/` en `test/src/`, sufijo `_test.dart`, nombres descriptivos, `group()` por unidad.
- Deterministas: sin red ni timers reales.
- Helpers compartidos en `test/helpers/`; datos de prueba reutilizables.
- Round-trip `toJson` → `fromJson` por modelo; los repositorios se prueban con una base en memoria y un adapter HTTP falso.
- Test de regresión por cada bug corregido.

## Git
- Conventional Commits en minúscula: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`, `build`, `style`, `perf`.
- Un commit por cambio lógico, con sus tests.
- No hacer push, force-push ni reset duro sin confirmación.
