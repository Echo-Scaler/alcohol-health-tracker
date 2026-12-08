import 'dart:convert';
import 'dart:typed_data';

import 'package:alcohol_health_app/core/storage/secure_token_storage.dart';
import 'package:dio/dio.dart';

class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage([this._token]);

  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteToken() async {
    _token = null;
  }
}

typedef FakeDioHandler = ({
  int statusCode,
  Map<String, dynamic> body,
}) Function(RequestOptions options);

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this._handler);

  final FakeDioHandler _handler;
  final List<RequestOptions> capturedRequests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    capturedRequests.add(options);
    final result = _handler(options);
    final payload = jsonEncode(result.body);

    return ResponseBody.fromString(
      payload,
      result.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
