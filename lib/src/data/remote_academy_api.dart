import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';
import 'academy_api.dart';

class RemoteAcademyApi implements AcademyApi {
  RemoteAcademyApi({required String baseUrl})
    : _baseUri = Uri.parse(
        baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl,
      );

  final Uri _baseUri;

  @override
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    final http.Response response = await http.post(
      _baseUri.resolve('/auth/login'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(<String, String>{'email': email, 'password': password}),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    return UserProfile(
      id: payload['id'] as String,
      name: payload['name'] as String,
      email: payload['email'] as String,
      learningHours: payload['learningHours'] as int,
      completedCourses: payload['completedCourses'] as int,
      role: (payload['role'] as String?) ?? 'user',
    );
  }

  @override
  Future<List<Course>> fetchCourses() async {
    final http.Response response = await http.get(_baseUri.resolve('/courses'));
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _courseFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<Bundle>> fetchBundles() async {
    final http.Response response = await http.get(_baseUri.resolve('/bundles'));
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _bundleFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<ScheduleItem>> fetchSchedule() async {
    final http.Response response = await http.get(
      _baseUri.resolve('/schedule'),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _scheduleFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final String message =
          _tryExtractError(response.body) ??
          'Request failed (${response.statusCode})';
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
    final List<Lesson> lessons = (json['lessons'] as List<dynamic>)
        .map((dynamic item) => _lessonFromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    final List<CourseSection> sections = (json['sections'] as List<dynamic>? ??
            <dynamic>[])
        .map((dynamic item) => _sectionFromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    return Course(
      id: json['id'] as String,
      title: json['title'] as String,
      instructor: json['instructor'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      lessons: lessons,
      rating: (json['rating'] as num).toDouble(),
      progress: (json['progress'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      price: json['price'] as String?,
      sections: sections,
      liveClassAt:
          json['liveClassAt'] == null
              ? null
              : DateTime.parse(json['liveClassAt'] as String),
      liveClassUrl: json['liveClassUrl'] as String?,
    );
  }

  Lesson _lessonFromJson(Map<String, dynamic> json) {
    return Lesson(
      id: (json['id'] as String?) ?? 'lesson-${json['title']}',
      title: json['title'] as String,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    );
  }

  CourseSection _sectionFromJson(Map<String, dynamic> json) {
    return CourseSection(
      id: (json['id'] as String?) ?? 'section-${json['title']}',
      title: json['title'] as String,
      durationLabel: (json['durationLabel'] as String?) ?? '00:00:00',
      lessons: (json['lessons'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic item) => _lessonFromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Bundle _bundleFromJson(Map<String, dynamic> json) {
    return Bundle(
      id: json['id'] as String,
      title: json['title'] as String,
      price: json['price'] as String,
      imageUrl: json['imageUrl'] as String,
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
