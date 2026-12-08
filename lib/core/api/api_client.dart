import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io' show SocketException;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

/// The only class that sends HTTP requests (R5, R9, R11).
///
/// One instance per host: OMDb, MockAPI, dummyjson. Repositories call
/// [get] / [post] / [put] / [delete] and get decoded JSON back, or an
/// [ApiException] — never an http.Response, never a token.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this.store,
    this.basePath = '',
    this.defaultQuery = const {},
    this.timeout = defaultTimeout,
  });

  /// Change it here and only here (defence task 3).
  static const defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final String host;
  final String basePath;
  final SecureStore? store;

  /// Added to every request, e.g. {'apikey': ...} for OMDb. Never logged.
  final Map<String, String> defaultQuery;
  final Duration timeout;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query, expect: const {200});

  /// Creating returns 201 on a REST backend (R8).
  Future<Object?> post(
    String path,
    Object body, {
    Set<int> expect = const {201},
  }) => _send('POST', path, body: body, expect: expect);

  Future<Object?> put(String path, Object body) =>
      _send('PUT', path, body: body, expect: const {200});

  /// MockAPI answers 200 with the deleted item; others answer 204.
  Future<Object?> delete(String path) =>
      _send('DELETE', path, expect: const {200, 204});

  Uri uri(String path, [Map<String, String>? query]) {
    final params = {...defaultQuery, ...?query};
    return Uri.https(host, '$basePath$path', params.isEmpty ? null : params);
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    required Set<int> expect,
  }) async {
    final request = http.Request(method, uri(path, query))
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    final token = await store?.readToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final watch = Stopwatch()..start();
    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException catch (e) {
      throw NoConnectionException(e.message);
    } on TimeoutException {
      throw NoConnectionException('No answer in ${timeout.inSeconds} s');
    } on http.ClientException catch (e) {
      // On the web a network failure arrives as ClientException.
      throw NoConnectionException(e.message);
    }

    _log(method, path, response.statusCode, watch.elapsed);
    _check(response, expect);
    return _decode(response);
  }

  void _check(http.Response response, Set<int> expect) {
    final status = response.statusCode;
    if (expect.contains(status)) return;
    throw switch (status) {
      401 => const UnauthorizedException(),
      404 => const NotFoundException(),
      >= 400 && < 500 => RequestException(status),
      >= 500 => ServerException(status),
      _ => BadResponseException('Expected $expect, got $status'),
    };
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('Not JSON: ${e.message}');
    }
  }

  /// Debug only; logs the path, never the query (OMDb key) or the token.
  void _log(String method, String path, int status, Duration time) {
    if (kDebugMode) {
      log(
        '$method $basePath$path → $status in ${time.inMilliseconds} ms',
        name: 'api',
      );
    }
  }
}
