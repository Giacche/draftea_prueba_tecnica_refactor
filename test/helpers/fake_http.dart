import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:pokedex_app/src/config/http_client/api_client.dart';
import 'package:pokedex_app/src/config/observability/error_reporter.dart';

typedef Responder = ResponseBody Function(RequestOptions options);

ResponseBody jsonBody(Object body, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// Scripted HTTP adapter: each path has a responder, and unknown paths behave
/// like a lost connection.
class FakeHttp implements HttpClientAdapter {
  final routes = <String, Responder>{};
  final requests = <RequestOptions>[];

  void json(String path, Object body, {int status = 200}) =>
      routes[path] = (_) => jsonBody(body, status: status);

  void on(String path, Responder responder) => routes[path] = responder;

  /// The connection drops for [path].
  void offline(String path) => routes.remove(path);

  void offlineEverywhere() => routes.clear();

  int count(String path) => requests.where((r) => r.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final responder = routes[options.path];
    if (responder == null) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    return responder(options);
  }

  @override
  void close({bool force = false}) {}

  Dio get dio =>
      Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = this;
}

/// Keeps what was reported so tests can assert on it.
class RecordingReporter implements ErrorReporter {
  final contexts = <String>[];

  @override
  void report(String context, Object error, [StackTrace? stackTrace]) =>
      contexts.add(context);
}

ApiClient apiClientFor(FakeHttp http, ErrorReporter reporter) =>
    ApiClient(http.dio, reporter);
