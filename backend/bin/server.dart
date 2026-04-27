import 'dart:convert';
import 'dart:io';

import 'package:academy_backend/src/mock_data.dart';

Future<void> main(List<String> args) async {
  final int port = int.tryParse(Platform.environment['PORT'] ?? '8080') ?? 8080;
  final HttpServer server = await HttpServer.bind(InternetAddress.anyIPv4, port);

  stdout.writeln('Academy mock backend running at http://${server.address.host}:$port');

  await for (final HttpRequest request in server) {
    _handle(request);
  }
}

void _handle(HttpRequest request) async {
  _setCors(request.response);

  if (request.method == 'OPTIONS') {
    request.response.statusCode = HttpStatus.noContent;
    await request.response.close();
    return;
  }

  final List<String> segments = request.uri.pathSegments;
  try {
    if (segments.length == 2 && segments[0] == 'auth' && segments[1] == 'login' && request.method == 'POST') {
      final String body = await utf8.decoder.bind(request).join();
      final Map<String, dynamic> payload = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
      final String email = (payload['email'] as String?)?.trim() ?? '';
      final String password = (payload['password'] as String?) ?? '';

      if (email.isEmpty || password.length < 4) {
        _json(request.response, <String, dynamic>{'error': 'Please provide a valid email and password.'}, statusCode: HttpStatus.badRequest);
        return;
      }

      _json(request.response, mockUser(email));
      return;
    }

    if (segments.length == 1 && segments[0] == 'courses' && request.method == 'GET') {
      _json(request.response, <String, dynamic>{'items': mockCourses()});
      return;
    }

    if (segments.length == 1 && segments[0] == 'schedule' && request.method == 'GET') {
      _json(request.response, <String, dynamic>{'items': mockSchedule()});
      return;
    }

    if (segments.length == 1 && segments[0] == 'health' && request.method == 'GET') {
      _json(request.response, <String, dynamic>{'status': 'ok'});
      return;
    }

    _json(request.response, <String, dynamic>{'error': 'Not found'}, statusCode: HttpStatus.notFound);
  } catch (error) {
    _json(request.response, <String, dynamic>{'error': error.toString()}, statusCode: HttpStatus.internalServerError);
  }
}

void _setCors(HttpResponse response) {
  response.headers
    ..set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8')
    ..set(HttpHeaders.accessControlAllowOriginHeader, '*')
    ..set(HttpHeaders.accessControlAllowHeadersHeader, 'Content-Type, Authorization')
    ..set(HttpHeaders.accessControlAllowMethodsHeader, 'GET,POST,OPTIONS');
}

void _json(HttpResponse response, Map<String, dynamic> payload, {int statusCode = HttpStatus.ok}) {
  response.statusCode = statusCode;
  response.write(jsonEncode(payload));
  response.close();
}

