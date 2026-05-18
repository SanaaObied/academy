import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/academy_api.dart';
import '../models/models.dart';
import 'subcontrollers.dart';

class AcademyController extends ChangeNotifier {
  AcademyController({required AcademyApi api}) : _api = api {
    studentController = StudentController(this);
    courseController = CourseController(this);
    adminActions = AdminActions(this);
  }

  // Domain-specific facades to keep UI code focused on rendering and intent.
  late final StudentController studentController;
  late final CourseController courseController;
  late final AdminActions adminActions;

  static const String _userIdKey = 'academy.userId';
  static const String _userNameKey = 'academy.userName';
  static const String _userEmailKey = 'academy.userEmail';
  static const String _userRoleKey = 'academy.userRole';
  static const String _userPhotoUrlKey = 'academy.userPhotoUrl';
  static const String _learningHoursKey = 'academy.learningHours';
  static const String _completedCoursesKey = 'academy.completedCourses';
  static const String _enrolledCourseIdsKey = 'academy.enrolledCourseIds';
  static const String _downloadedCourseIdsKey = 'academy.downloadedCourseIds';
  static const String _wishlistedCourseIdsKey = 'academy.wishlistedCourseIds';
  static const String _completedLessonIdsKey = 'academy.completedLessonIds';
  static const String _biographyKey = 'academy.biography';
  static const String _facebookLinkKey = 'academy.facebookLink';
  static const String _twitterLinkKey = 'academy.twitterLink';
  static const String _linkedinLinkKey = 'academy.linkedinLink';

  final AcademyApi _api;

  UserProfile? user;
  bool isLoading = false;
  String? errorMessage;

  List<Course> courses = <Course>[];
  List<Bundle> bundles = <Bundle>[];
  List<ScheduleItem> schedule = <ScheduleItem>[];

  final Set<String> _enrolledCourseIds = <String>{};
  final Set<String> _downloadedCourseIds = <String>{};
  final Set<String> _wishlistedCourseIds = <String>{};
  final Set<String> _completedLessonIds = <String>{};

  bool get isAuthenticated => user != null;
  bool get isAdmin => user?.role == 'admin';
  int get enrolledCount => _enrolledCourseIds.length;
  int get downloadedCount => _downloadedCourseIds.length;

  bool isEnrolled(String courseId) => _enrolledCourseIds.contains(courseId);
  bool isDownloaded(String courseId) => _downloadedCourseIds.contains(courseId);
  bool isWishlisted(String courseId) => _wishlistedCourseIds.contains(courseId);

  Future<void> restoreSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    _enrolledCourseIds
      ..clear()
      ..addAll(prefs.getStringList(_enrolledCourseIdsKey) ?? <String>[]);
    _downloadedCourseIds
      ..clear()
      ..addAll(prefs.getStringList(_downloadedCourseIdsKey) ?? <String>[]);
    _wishlistedCourseIds
      ..clear()
      ..addAll(prefs.getStringList(_wishlistedCourseIdsKey) ?? <String>[]);
    _completedLessonIds
      ..clear()
      ..addAll(prefs.getStringList(_completedLessonIdsKey) ?? <String>[]);

    final String? email = prefs.getString(_userEmailKey);
    if (email == null || email.isEmpty) {
      notifyListeners();
      return;
    }

    user = UserProfile(
      id: prefs.getString(_userIdKey) ?? 'u-01',
      name: prefs.getString(_userNameKey) ?? 'Student Demo',
      email: email,
      learningHours: prefs.getInt(_learningHoursKey) ?? 120,
      completedCourses: prefs.getInt(_completedCoursesKey) ?? 6,
      role: prefs.getString(_userRoleKey) ?? 'user',
      photoUrl: prefs.getString(_userPhotoUrlKey),
      biography: prefs.getString(_biographyKey),
      facebookLink: prefs.getString(_facebookLinkKey),
      twitterLink: prefs.getString(_twitterLinkKey),
      linkedinLink: prefs.getString(_linkedinLinkKey),
    );

    await _loadDashboard();
    await _persistState();
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      errorMessage = null;
      user = await _api.login(email: email, password: password);
      await _loadDashboard();
      await _persistState();
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshData() async {
    if (!isAuthenticated) {
      return;
    }
    _setLoading(true);
    try {
      errorMessage = null;
      await _loadDashboard();
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateAdminProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String photoUrl,
  }) async {
    if (!isAuthenticated) {
      throw Exception('You need to sign in before updating the profile.');
    }

    _setLoading(true);
    try {
      errorMessage = null;

      final String fullName = <String>[
        firstName.trim(),
        lastName.trim(),
      ].where((String value) => value.isNotEmpty).join(' ');

      if (fullName.isEmpty) {
        throw Exception('Name is required.');
      }
      if (email.trim().isEmpty) {
        throw Exception('Email is required.');
      }

      user = UserProfile(
        id: user!.id,
        name: fullName,
        email: email.trim(),
        learningHours: user!.learningHours,
        completedCourses: user!.completedCourses,
        role: user!.role,
        photoUrl: photoUrl.trim().isEmpty ? null : photoUrl.trim(),
        biography: user!.biography,
        facebookLink: user!.facebookLink,
        twitterLink: user!.twitterLink,
        linkedinLink: user!.linkedinLink,
      );
      notifyListeners();
      await _persistState();
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateAdminPassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (!isAuthenticated) {
      throw Exception('You need to sign in before updating the password.');
    }

    _setLoading(true);
    try {
      errorMessage = null;

      if (currentPassword.trim().isEmpty) {
        throw Exception('Current password is required.');
      }
      if (newPassword.trim().length < 4) {
        throw Exception('New password must be at least 4 characters.');
      }
      if (newPassword != confirmPassword) {
        throw Exception('Passwords do not match.');
      }

      // Mock backend flow: validation only.
      notifyListeners();
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateStudentProfile({
    required String firstName,
    required String lastName,
    required String biography,
    required String facebookLink,
    required String twitterLink,
    required String linkedinLink,
    required String photoUrl,
  }) async {
    if (!isAuthenticated) {
      throw Exception('You need to sign in before updating the profile.');
    }

    _setLoading(true);
    try {
      errorMessage = null;

      final String fullName = <String>[
        firstName.trim(),
        lastName.trim(),
      ].where((String value) => value.isNotEmpty).join(' ');

      if (fullName.isEmpty) {
        throw Exception('Name is required.');
      }

      user = UserProfile(
        id: user!.id,
        name: fullName,
        email: user!.email,
        learningHours: user!.learningHours,
        completedCourses: user!.completedCourses,
        role: user!.role,
        photoUrl: photoUrl.trim().isEmpty ? null : photoUrl.trim(),
        biography: biography.trim(),
        facebookLink: facebookLink.trim(),
        twitterLink: twitterLink.trim(),
        linkedinLink: linkedinLink.trim(),
      );
      notifyListeners();
      await _persistState();
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<Course> createCourse({
    required String title,
    required String category,
    required String courseType,
    required String level,
    required String language,
    required bool isFreeCourse,
    required String price,
    required bool limitedTime,
    required String months,
    String? imageUrl,
  }) async {
    if (!isAuthenticated) {
      throw Exception('You need to sign in before creating a course.');
    }

    _setLoading(true);
    try {
      errorMessage = null;
      final String normalizedPrice =
          isFreeCourse
              ? 'Free'
              : (price.trim().isEmpty
                  ? '\$0'
                  : (price.trim().startsWith('\$')
                      ? price.trim()
                      : '\$${price.trim()}'));

      final Course draftCourse = Course(
        id: 'c-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        instructor: user?.name ?? 'Admin',
        category: category,
        subcategory: category,
        description:
            '$courseType course | $level | $language${limitedTime && months.trim().isNotEmpty ? ' | $months month access' : ''}',
        lessons: <Lesson>[],
        rating: 0,
        progress: 0,
        price: normalizedPrice,
        imageUrl: imageUrl,
      );

      final Course createdCourse = await _api.createCourse(draftCourse);
      courses = <Course>[createdCourse, ...courses];
      notifyListeners();
      return createdCourse;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<Lesson> addLesson({
    required String courseId,
    required String title,
    required String type,
    required String section,
    required String videoUrl,
    required String duration,
    required String thumbnailUrl,
    required String captionUrl,
    required String summary,
    required bool isFree,
  }) async {
    if (!isAuthenticated) {
      throw Exception('You need to sign in before adding a lesson.');
    }

    _setLoading(true);
    try {
      errorMessage = null;

      // Parse duration (format: "HH:MM:SS")
      int durationMinutes = 0;
      try {
        final List<String> parts = duration.split(':');
        if (parts.length == 3) {
          final int hours = int.tryParse(parts[0]) ?? 0;
          final int minutes = int.tryParse(parts[1]) ?? 0;
          durationMinutes = (hours * 60) + minutes;
        }
      } catch (_) {
        // Default to 0 if parsing fails
      }

      final Lesson newLesson = Lesson(
        id: 'l-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        durationMinutes: durationMinutes,
        type: type,
        section: section,
        videoUrl: videoUrl.trim(),
        thumbnailUrl: thumbnailUrl.trim(),
        captionUrl: captionUrl.trim(),
        summary: summary.trim(),
        isFree: isFree,
      );

      final Lesson createdLesson = await _api.createLesson(
        courseId: courseId,
        lesson: newLesson,
      );

      // Update the course lessons
      final int courseIndex = courses.indexWhere(
        (Course c) => c.id == courseId,
      );
      if (courseIndex >= 0) {
        final Course oldCourse = courses[courseIndex];
        final Course updatedCourse = Course(
          id: oldCourse.id,
          title: oldCourse.title,
          instructor: oldCourse.instructor,
          category: oldCourse.category,
          subcategory: oldCourse.subcategory,
          description: oldCourse.description,
          lessons: <Lesson>[createdLesson, ...oldCourse.lessons],
          rating: oldCourse.rating,
          progress: oldCourse.progress,
          imageUrl: oldCourse.imageUrl,
          price: oldCourse.price,
          sections: oldCourse.sections,
          liveClassAt: oldCourse.liveClassAt,
          liveClassUrl: oldCourse.liveClassUrl,
        );
        courses[courseIndex] = updatedCourse;
        notifyListeners();
      }

      return createdLesson;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<UserProfile> addStudent({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    if (!isAuthenticated) {
      throw Exception('You need to sign in before adding a student.');
    }

    _setLoading(true);
    try {
      errorMessage = null;

      if (firstName.trim().isEmpty) {
        throw Exception('First name is required.');
      }
      if (email.trim().isEmpty) {
        throw Exception('Email is required.');
      }
      if (password.trim().isEmpty) {
        throw Exception('Password is required.');
      }

      final UserProfile newStudent = await _api.createStudent(
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim(),
        password: password,
      );

      notifyListeners();
      return newStudent;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<List<UserProfile>> fetchAllUsers() async {
    if (!isAuthenticated) {
      throw Exception('You need to sign in before loading users.');
    }

    _setLoading(true);
    try {
      errorMessage = null;
      return await _api.fetchAllUsers();
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> enrollStudent({
    required String userId,
    required String courseId,
  }) async {
    if (!isAuthenticated) {
      throw Exception('You need to sign in before enrolling a student.');
    }

    _setLoading(true);
    try {
      errorMessage = null;
      final bool result = await _api.enrollStudent(
        userId: userId,
        courseId: courseId,
      );
      notifyListeners();
      return result;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadDashboard() async {
    final List<dynamic> result = await Future.wait<dynamic>(<Future<dynamic>>[
      _api.fetchCourses(),
      _api.fetchBundles(),
      _api.fetchSchedule(),
    ]);

    courses = result[0] as List<Course>;
    bundles = result[1] as List<Bundle>;
    schedule = result[2] as List<ScheduleItem>;

    if (_enrolledCourseIds.isEmpty && courses.isNotEmpty) {
      _enrolledCourseIds.add(courses.first.id);
    }

    notifyListeners();
  }

  void toggleEnrollment(String courseId) {
    if (_enrolledCourseIds.contains(courseId)) {
      _enrolledCourseIds.remove(courseId);
      _downloadedCourseIds.remove(courseId);
    } else {
      _enrolledCourseIds.add(courseId);
    }
    notifyListeners();
    unawaited(_persistState());
  }

  void enrollCourse(String courseId) {
    if (_enrolledCourseIds.add(courseId)) {
      notifyListeners();
      unawaited(_persistState());
    }
  }

  void toggleDownload(String courseId) {
    if (!_enrolledCourseIds.contains(courseId)) {
      return;
    }

    if (_downloadedCourseIds.contains(courseId)) {
      _downloadedCourseIds.remove(courseId);
    } else {
      _downloadedCourseIds.add(courseId);
    }
    notifyListeners();
    unawaited(_persistState());
  }

  void toggleWishlist(String courseId) {
    if (_wishlistedCourseIds.contains(courseId)) {
      _wishlistedCourseIds.remove(courseId);
    } else {
      _wishlistedCourseIds.add(courseId);
    }
    notifyListeners();
    unawaited(_persistState());
  }

  bool isLessonCompleted(String lessonId) =>
      _completedLessonIds.contains(lessonId);

  void toggleLessonCompleted(String lessonId) {
    if (_completedLessonIds.contains(lessonId)) {
      _completedLessonIds.remove(lessonId);
    } else {
      _completedLessonIds.add(lessonId);
    }
    notifyListeners();
    unawaited(_persistState());
  }

  int completedLessonsFor(Course course) {
    return course.lessons
        .where((Lesson lesson) => isLessonCompleted(lesson.id))
        .length;
  }

  double progressFor(Course course) {
    if (course.lessons.isEmpty) {
      return 0;
    }
    return completedLessonsFor(course) / course.lessons.length;
  }

  void logout() {
    user = null;
    courses = <Course>[];
    bundles = <Bundle>[];
    schedule = <ScheduleItem>[];
    _enrolledCourseIds.clear();
    _downloadedCourseIds.clear();
    _wishlistedCourseIds.clear();
    _completedLessonIds.clear();
    errorMessage = null;
    notifyListeners();
    unawaited(_clearPersistedState());
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> _persistState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (user == null) {
      return;
    }

    await prefs.setString(_userIdKey, user!.id);
    await prefs.setString(_userNameKey, user!.name);
    await prefs.setString(_userEmailKey, user!.email);
    await prefs.setString(_userRoleKey, user!.role);
    await prefs.setInt(_learningHoursKey, user!.learningHours);
    await prefs.setInt(_completedCoursesKey, user!.completedCourses);
    await prefs.setStringList(
      _enrolledCourseIdsKey,
      _enrolledCourseIds.toList(growable: false),
    );
    await prefs.setStringList(
      _downloadedCourseIdsKey,
      _downloadedCourseIds.toList(growable: false),
    );
    await prefs.setStringList(
      _wishlistedCourseIdsKey,
      _wishlistedCourseIds.toList(growable: false),
    );
    await prefs.setStringList(
      _completedLessonIdsKey,
      _completedLessonIds.toList(growable: false),
    );
    await prefs.setString(_userPhotoUrlKey, user!.photoUrl ?? '');
    await prefs.setString(_biographyKey, user!.biography ?? '');
    await prefs.setString(_facebookLinkKey, user!.facebookLink ?? '');
    await prefs.setString(_twitterLinkKey, user!.twitterLink ?? '');
    await prefs.setString(_linkedinLinkKey, user!.linkedinLink ?? '');
  }

  Future<void> _clearPersistedState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userRoleKey);
    await prefs.remove(_learningHoursKey);
    await prefs.remove(_completedCoursesKey);
    await prefs.remove(_enrolledCourseIdsKey);
    await prefs.remove(_downloadedCourseIdsKey);
    await prefs.remove(_wishlistedCourseIdsKey);
    await prefs.remove(_completedLessonIdsKey);
    await prefs.remove(_userPhotoUrlKey);
    await prefs.remove(_biographyKey);
    await prefs.remove(_facebookLinkKey);
    await prefs.remove(_twitterLinkKey);
    await prefs.remove(_linkedinLinkKey);
  }
}
