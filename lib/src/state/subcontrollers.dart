import '../models/models.dart';
import 'academy_controller.dart';

/// Small facade controllers that encapsulate business operations for
/// specific domains. They delegate to the central [AcademyController]
/// (which holds the backing API and persistence logic).

class StudentController {
  StudentController(this._parent);

  final AcademyController _parent;

  Future<UserProfile> addStudent({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    return _parent.addStudent(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
  }

  Future<List<UserProfile>> fetchAllUsers() => _parent.fetchAllUsers();

  Future<bool> enrollStudent({
    required String userId,
    required String courseId,
  }) => _parent.enrollStudent(userId: userId, courseId: courseId);
}

class CourseController {
  CourseController(this._parent);

  final AcademyController _parent;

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
    return _parent.createCourse(
      title: title,
      category: category,
      courseType: courseType,
      level: level,
      language: language,
      isFreeCourse: isFreeCourse,
      price: price,
      limitedTime: limitedTime,
      months: months,
      imageUrl: imageUrl,
    );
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
  }) => _parent.addLesson(
    courseId: courseId,
    title: title,
    type: type,
    section: section,
    videoUrl: videoUrl,
    duration: duration,
    thumbnailUrl: thumbnailUrl,
    captionUrl: captionUrl,
    summary: summary,
    isFree: isFree,
  );
}

class AdminActions {
  AdminActions(this._parent);

  final AcademyController _parent;

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String photoUrl,
  }) => _parent.updateAdminProfile(
    firstName: firstName,
    lastName: lastName,
    email: email,
    photoUrl: photoUrl,
  );

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) => _parent.updateAdminPassword(
    currentPassword: currentPassword,
    newPassword: newPassword,
    confirmPassword: confirmPassword,
  );
}
