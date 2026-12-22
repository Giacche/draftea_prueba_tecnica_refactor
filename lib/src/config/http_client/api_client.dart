import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/config/observability/error_reporter.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';
import 'package:pokedex_app/src/shared/error/result.dart';

/// True when [error] means the request never got an answer (offline,
/// timeout, DNS), as opposed to the server rejecting it.
bool isOfflineError(DioException error) => switch (error.type) {
  DioExceptionType.badResponse => false,
  _ => true,
};

/// Single HTTP entry point. It never throws: transport and parsing errors
/// come back as a [Failure], so the repositories only branch on a [Result].
@lazySingleton
class ApiClient {
  const new(this._dio, this._reporter);

  final Dio _dio;
  final ErrorReporter _reporter;

  Future<Result<T>> get<T>(
    String path, {
    required String context,
    required T Function(Map<String, dynamic> json) fromJson,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return Success(fromJson(response.data!));
    } on DioException catch (e, st) {
      _reporter.report(context, e, st);
      return Failed(_failureFor(e));
    } on Object catch (e, st) {
      _reporter.report(context, e, st);
      return const Failed(UnknownFailure());
    }
  }

  Failure _failureFor(DioException e) {
    if (e.type != DioExceptionType.badResponse) return const NetworkFailure();
    final status = e.response?.statusCode;
    if (status == 404) return const NotFoundFailure();
    return ServerFailure(statusCode: status);
  }
}
