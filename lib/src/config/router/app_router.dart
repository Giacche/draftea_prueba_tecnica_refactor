import 'package:go_router/go_router.dart';
import 'package:pokedex_app/src/features/pokemon/navigation/pokemon_router.dart';

GoRouter createRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [...PokemonRouter.routes],
  );
}
