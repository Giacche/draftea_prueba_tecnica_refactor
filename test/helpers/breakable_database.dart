import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';

class _Switch extends QueryInterceptor {
  bool broken = false;

  T _check<T>(T Function() run) {
    if (broken) throw StateError('database unavailable');
    return run();
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor e,
    String statement,
    List<Object?> args,
  ) => _check(() => super.runSelect(e, statement, args));

  @override
  Future<int> runInsert(
    QueryExecutor e,
    String statement,
    List<Object?> args,
  ) => _check(() => super.runInsert(e, statement, args));

  @override
  Future<int> runUpdate(
    QueryExecutor e,
    String statement,
    List<Object?> args,
  ) => _check(() => super.runUpdate(e, statement, args));

  @override
  Future<int> runDelete(
    QueryExecutor e,
    String statement,
    List<Object?> args,
  ) => _check(() => super.runDelete(e, statement, args));

  @override
  Future<void> runBatched(QueryExecutor e, BatchedStatements statements) =>
      _check(() => super.runBatched(e, statements));
}

/// In-memory database that can start failing every statement on demand.
class BreakableDatabase {
  factory() {
    final toggle = _Switch();
    final db = AppDatabase.forTesting(
      NativeDatabase.memory().interceptWith(toggle),
    );
    return BreakableDatabase._(db, toggle);
  }

  new _(this.db, this._switch);

  final AppDatabase db;
  final _Switch _switch;

  void breakIt() => _switch.broken = true;
}
