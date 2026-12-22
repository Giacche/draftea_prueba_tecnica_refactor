import 'package:pokedex_app/src/config/app_config.dart';

String spriteUrlFor(int id) => '${AppConfig.spriteBaseUrl}/$id.png';

/// Extracts the numeric id from `https://pokeapi.co/api/v2/pokemon/25/`.
int pokemonIdFromUrl(String url) {
  final segments = Uri.parse(url).pathSegments.where((s) => s.isNotEmpty);
  final id = segments.isEmpty ? null : int.tryParse(segments.last);
  if (id == null) throw FormatException('Invalid pokemon url: $url');
  return id;
}
