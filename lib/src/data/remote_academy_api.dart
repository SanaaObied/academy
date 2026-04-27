import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';
import 'academy_api.dart';

class RemoteAcademyApi implements AcademyApi {
  RemoteAcademyApi({required String baseUrl})
      : _baseUri = Uri.parse(baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl);

  final Uri _baseUri;

  @override
  Future<UserProfile> login({required String email, required String password}) async {
    final http.Response response = await http.post(
      _baseUri.resolve('/auth/login'),
      headers: <String, String>{'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(<String, String>{'email': email, 'password': password}),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    return UserProfile(
      id: payload['id'] as String,
      name: payload['name'] as String,
      email: payload['email'] as String,
      learningHours: payload['learningHours'] as int,
      completedCourses: payload['completedCourses'] as int,
    );
  }

  @override
  Future<List<Course>> fetchCourses() async {
    final http.Response response = await http.get(_baseUri.resolve('/courses'));
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items.map((dynamic item) => _courseFromJson(item as Map<String, dynamic>)).toList(growable: false);
  }

  @override
  Future<List<ScheduleItem>> fetchSchedule() async {
    final http.Response response = await http.get(_baseUri.resolve('/schedule'));
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items.map((dynamic item) => _scheduleFromJson(item as Map<String, dynamic>)).toList(growable: false);
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final String message = _tryExtractError(response.body) ?? 'Request failed (${response.statusCode})';
      throw Exception(message);
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected API response format.');
    }
    return decoded;
  }

  String? _tryExtractError(String body) {
    try {
      final dynamic decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded['error'] as String?;
      }
    } catch (_) {
      // Ignore parse failures and fall back to generic message.
    }
    return null;
  }

  Course _courseFromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      title: json['title'] as String,
      instructor: json['instructor'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      lessons: (json['lessons'] as List<dynamic>)
          .map((dynamic item) => Lesson(
                title: (item as Map<String, dynamic>)['title'] as String,
                durationMinutes: item['durationMinutes'] as int,
              ))
          .toList(growable: false),
      rating: (json['rating'] as num).toDouble(),
      progress: (json['progress'] as num).toDouble(),
    );
  }

  ScheduleItem _scheduleFromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: json['id'] as String,
      title: json['title'] as String,
      courseTitle: json['courseTitle'] as String,
      startAt: DateTime.parse(json['startAt'] as String),
      durationMinutes: json['durationMinutes'] as int,
    );
  }
}

