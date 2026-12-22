import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';

import '../../../helpers/fake_http.dart';

void main() {
  late FakeHttp http;
  late RecordingReporter reporter;

  setUp(() {
    http = FakeHttp();
    reporter = RecordingReporter();
  });

  Future<Object?> get(String path) async {
    final result = await apiClientFor(http, reporter).get<int>(
      path,
      context: 'test',
      queryParameters: {'limit': 20},
      fromJson: (json) => json['value'] as int,
    );
    return result.when<Object?>(success: (v) => v, failure: (f) => f);
  }

  test('parses the body and forwards the query parameters', () async {
    http.json('/x', {'value': 7});

    expect(await get('/x'), 7);
    expect(http.requests.single.queryParameters, {'limit': 20});
    expect(reporter.contexts, isEmpty);
  });

  test('maps a missing connection to NetworkFailure and reports it', () async {
    expect(await get('/x'), const NetworkFailure());
    expect(reporter.contexts, ['test']);
  });

  test('maps timeouts to NetworkFailure', () async {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.unknown,
    ]) {
      http.on('/x', (o) => throw DioException(requestOptions: o, type: type));
      expect(await get('/x'), const NetworkFailure(), reason: '$type');
    }
  });

  test('maps 404 to NotFoundFailure', () async {
    http.json('/x', <String, dynamic>{}, status: 404);

    expect(await get('/x'), const NotFoundFailure());
  });

  test('maps other statuses to ServerFailure with the code', () async {
    http.json('/x', <String, dynamic>{}, status: 500);

    expect(await get('/x'), const ServerFailure(statusCode: 500));
  });

  test('maps an unexpected payload to UnknownFailure and reports it', () async {
    http.json('/x', {'unexpected': true});

    expect(await get('/x'), const UnknownFailure());
    expect(reporter.contexts, ['test']);
  });
}
