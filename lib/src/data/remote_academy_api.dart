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
      photoUrl: payload['photoUrl'] as String?,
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
  Future<Course> createCourse(Course course) async {
    return course;
  }

  @override
  Future<Lesson> createLesson({
    required String courseId,
    required Lesson lesson,
  }) async {
    // Stub implementation for future HTTP integration
    return lesson;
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
    final List<Lesson> lessons = (json['lessons'] as List<dynamic>? ??
            <dynamic>[])
        .map((dynamic item) => _lessonFromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    final List<CourseSection> sections = (json['sections'] as List<dynamic>? ??
            <dynamic>[])
        .map((dynamic item) => _sectionFromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    return Course(
      id: (json['id'] as String?) ?? 'course-${json['title'] ?? 'untitled'}',
      title: (json['title'] as String?) ?? 'Untitled course',
      instructor: (json['instructor'] as String?) ?? 'Academy',
      category: (json['category'] as String?) ?? 'General',
      subcategory:
          (json['subcategory'] as String?) ??
          (json['category'] as String?) ??
          'General',
      description: (json['description'] as String?) ?? '',
      lessons: lessons,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      price: json['price'] as String?,
      sections: sections,
      liveClassAt:
          (json['liveClassAt'] as String?) == null ||
                  (json['liveClassAt'] as String).isEmpty
              ? null
              : DateTime.parse(json['liveClassAt'] as String),
      liveClassUrl: json['liveClassUrl'] as String?,
    );
  }

  Lesson _lessonFromJson(Map<String, dynamic> json) {
    return Lesson(
      id: (json['id'] as String?) ?? 'lesson-${json['title']}',
      title: (json['title'] as String?) ?? 'Untitled lesson',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    );
  }

  CourseSection _sectionFromJson(Map<String, dynamic> json) {
    return CourseSection(
      id: (json['id'] as String?) ?? 'section-${json['title']}',
      title: (json['title'] as String?) ?? 'Untitled section',
      durationLabel: (json['durationLabel'] as String?) ?? '00:00:00',
      lessons: (json['lessons'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic item) => _lessonFromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Bundle _bundleFromJson(Map<String, dynamic> json) {
    return Bundle(
      id: (json['id'] as String?) ?? 'bundle-${json['title'] ?? 'untitled'}',
      title: (json['title'] as String?) ?? 'Untitled bundle',
      price: (json['price'] as String?) ?? 'Free',
      imageUrl: (json['imageUrl'] as String?) ?? '',
    );
  }

  ScheduleItem _scheduleFromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: (json['id'] as String?) ?? 'schedule-${json['title'] ?? 'item'}',
      title: (json['title'] as String?) ?? 'Untitled schedule item',
      courseTitle: (json['courseTitle'] as String?) ?? 'Course',
      startAt:
          DateTime.tryParse((json['startAt'] as String?) ?? '') ??
          DateTime.now(),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    );
  }

  // New API endpoints - stubs for future integration

  @override
  Future<List<UserProfile>> fetchAllUsers() async {
    final http.Response response = await http.get(
      _baseUri.resolve('/admin/users'),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _userFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<UserProfile> createStudent({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    // Stub implementation for future HTTP integration
    return UserProfile(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      name: '$firstName $lastName',
      email: email,
      learningHours: 0,
      completedCourses: 0,
      role: 'user',
    );
  }

  @override
  Future<bool> enrollStudent({
    required String userId,
    required String courseId,
  }) async {
    await http.post(
      _baseUri.resolve('/admin/enroll-student'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(<String, String>{
        'userId': userId,
        'courseId': courseId,
      }),
    );
    return true;
  }

  @override
  Future<bool> updateUserRole(String userId, String role) async {
    await http.post(
      _baseUri.resolve('/admin/users/$userId/role'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(<String, String>{'role': role}),
    );
    return true;
  }

  @override
  Future<bool> deactivateUser(String userId) async {
    await http.delete(_baseUri.resolve('/admin/users/$userId'));
    return true;
  }

  @override
  Future<List<Message>> fetchMessages() async {
    final http.Response response = await http.get(
      _baseUri.resolve('/messages'),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _messageFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<Message> sendMessage({
    required String recipientId,
    required String content,
  }) async {
    final http.Response response = await http.post(
      _baseUri.resolve('/messages/send'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(<String, dynamic>{
        'recipientId': recipientId,
        'content': content,
      }),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    return _messageFromJson(payload);
  }

  @override
  Future<List<PaymentRequest>> fetchPaymentRequests() async {
    final http.Response response = await http.get(
      _baseUri.resolve('/admin/payments'),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map(
          (dynamic item) =>
              _paymentRequestFromJson(item as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  @override
  Future<bool> approvePayment(String paymentId) async {
    await http.post(_baseUri.resolve('/admin/payments/$paymentId/approve'));
    return true;
  }

  @override
  Future<bool> rejectPayment(String paymentId, String reason) async {
    await http.post(
      _baseUri.resolve('/admin/payments/$paymentId/reject'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(<String, String>{'reason': reason}),
    );
    return true;
  }

  @override
  Future<List<Tutor>> fetchTutors() async {
    final http.Response response = await http.get(_baseUri.resolve('/tutors'));
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _tutorFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<TimeSlot>> fetchAvailableSlots(
    String tutorId,
    DateTime date,
  ) async {
    final http.Response response = await http.get(
      _baseUri.resolve('/tutors/$tutorId/slots?date=${date.toIso8601String()}'),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _timeSlotFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<bool> bookTutorSession({
    required String tutorId,
    required DateTime startTime,
    required int durationMinutes,
  }) async {
    await http.post(
      _baseUri.resolve('/tutors/$tutorId/book'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(<String, dynamic>{
        'startTime': startTime.toIso8601String(),
        'durationMinutes': durationMinutes,
      }),
    );
    return true;
  }

  @override
  Future<List<TrainingProgram>> fetchTrainingPrograms() async {
    final http.Response response = await http.get(
      _baseUri.resolve('/training-programs'),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map(
          (dynamic item) =>
              _trainingProgramFromJson(item as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  @override
  Future<bool> enrollTeamInProgram(
    String programId,
    List<String> userIds,
  ) async {
    await http.post(
      _baseUri.resolve('/training-programs/$programId/enroll-team'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(<String, dynamic>{'userIds': userIds}),
    );
    return true;
  }

  @override
  Future<List<Ebook>> fetchEbooks() async {
    final http.Response response = await http.get(_baseUri.resolve('/ebooks'));
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _ebookFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<bool> downloadEbook(String ebookId) async {
    await http.post(_baseUri.resolve('/ebooks/$ebookId/download'));
    return true;
  }

  @override
  Future<List<Affiliate>> fetchAffiliates() async {
    final http.Response response = await http.get(
      _baseUri.resolve('/admin/affiliates'),
    );
    final Map<String, dynamic> payload = _decodeObject(response);
    final List<dynamic> items = payload['items'] as List<dynamic>;
    return items
        .map((dynamic item) => _affiliateFromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<Map<String, dynamic>> getAffiliateStats(String affiliateId) async {
    final http.Response response = await http.get(
      _baseUri.resolve('/admin/affiliates/$affiliateId/stats'),
    );
    return _decodeObject(response);
  }

  @override
  Future<Map<String, dynamic>> generateSalesReport(String period) async {
    final http.Response response = await http.get(
      _baseUri.resolve('/admin/reports/sales?period=$period'),
    );
    return _decodeObject(response);
  }

  @override
  Future<Map<String, dynamic>> generateEnrollmentReport(String period) async {
    final http.Response response = await http.get(
      _baseUri.resolve('/admin/reports/enrollment?period=$period'),
    );
    return _decodeObject(response);
  }

  // JSON conversion helpers
  UserProfile _userFromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      learningHours: json['learningHours'] as int,
      completedCourses: json['completedCourses'] as int,
      role: (json['role'] as String?) ?? 'user',
    );
  }

  Message _messageFromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      content: json['content'] as String,
      sentAt: DateTime.parse(json['sentAt'] as String),
      isRead: (json['isRead'] as bool?) ?? false,
    );
  }

  PaymentRequest _paymentRequestFromJson(Map<String, dynamic> json) {
    return PaymentRequest(
      id: json['id'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      amount: json['amount'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      courseTitle: (json['courseTitle'] as String?) ?? 'Course Enrollment',
    );
  }

  Tutor _tutorFromJson(Map<String, dynamic> json) {
    return Tutor(
      id: json['id'] as String,
      name: json['name'] as String,
      specialty: json['specialty'] as String,
      rating: (json['rating'] as num).toDouble(),
      hourlyRate: json['hourlyRate'] as String,
      experience: (json['experience'] as String?) ?? '3+ years',
      imageUrl: json['imageUrl'] as String?,
    );
  }

  TimeSlot _timeSlotFromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['id'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      isAvailable: json['isAvailable'] as bool,
    );
  }

  TrainingProgram _trainingProgramFromJson(Map<String, dynamic> json) {
    return TrainingProgram(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      duration: json['duration'] as int,
      price: json['price'] as String,
      maxParticipants: (json['maxParticipants'] as int?) ?? 50,
    );
  }

  Ebook _ebookFromJson(Map<String, dynamic> json) {
    return Ebook(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      category: json['category'] as String,
      fileUrl: json['fileUrl'] as String,
      downloadCount: (json['downloadCount'] as int?) ?? 0,
      pages: (json['pages'] as int?) ?? 0,
    );
  }

  Affiliate _affiliateFromJson(Map<String, dynamic> json) {
    return Affiliate(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      totalCommission: (json['totalCommission'] as num).toDouble(),
      referrals: json['referrals'] as int,
      status: (json['status'] as String?) ?? 'active',
    );
  }
}
