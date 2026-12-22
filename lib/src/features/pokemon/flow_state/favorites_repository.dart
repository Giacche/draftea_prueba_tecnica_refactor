import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/config/observability/error_reporter.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_use_case.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';

@LazySingleton(as: FavoritesUseCase)
class FavoritesRepository implements FavoritesUseCase {
  new(this._db, this._reporter) : _now = DateTime.now;

  @visibleForTesting
  new withClock(this._db, this._reporter, this._now);

  final AppDatabase _db;
  final ErrorReporter _reporter;
  final DateTime Function() _now;

  @override
  Stream<List<PokemonSummaryModel>> watch() {
    final query = _db.select(_db.favorites)
      ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          PokemonSummaryModel(id: r.id, name: r.name, imageUrl: r.imageUrl),
      ],
    );
  }

  @override
  Future<void> toggle(PokemonSummaryModel pokemon) async {
    try {
      final row = await (_db.select(
        _db.favorites,
      )..where((t) => t.id.equals(pokemon.id))).getSingleOrNull();
      if (row != null) {
        await (_db.delete(
          _db.favorites,
        )..where((t) => t.id.equals(pokemon.id))).go();
        return;
      }
      await _db
          .into(_db.favorites)
          .insertOnConflictUpdate(
            FavoritesCompanion.insert(
              id: Value(pokemon.id),
              name: pokemon.name,
              imageUrl: pokemon.imageUrl,
              addedAt: _now(),
            ),
          );
    } on Object catch (e, st) {
      _reporter.report('Pokemon - Favorite toggle', e, st);
    }
  }
}
