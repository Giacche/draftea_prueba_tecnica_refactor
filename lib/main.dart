import 'package:flutter/widgets.dart';
import 'package:pokedex_app/src/config/app/app.dart';
import 'package:pokedex_app/src/config/bootstrap.dart';

Future<void> main() async {
  await bootstrap();
  runApp(const PokedexApp());
}
