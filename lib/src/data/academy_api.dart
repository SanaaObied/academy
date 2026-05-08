import '../models/models.dart';

abstract class AcademyApi {
  // Authentication
  Future<UserProfile> login({required String email, required String password});

  // Courses & Learning
  Future<List<Course>> fetchCourses();
  Future<Course> createCourse(Course course);
  Future<Lesson> createLesson({
    required String courseId,
    required Lesson lesson,
  });
  Future<List<Bundle>> fetchBundles();
  Future<List<ScheduleItem>> fetchSchedule();

  // User Management
  Future<List<UserProfile>> fetchAllUsers();
  Future<UserProfile> createStudent({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });
  Future<bool> enrollStudent({
    required String userId,
    required String courseId,
  });
  Future<bool> updateUserRole(String userId, String role);
  Future<bool> deactivateUser(String userId);

  // Messaging
  Future<List<Message>> fetchMessages();
  Future<Message> sendMessage({
    required String recipientId,
    required String content,
  });

  // Payments
  Future<List<PaymentRequest>> fetchPaymentRequests();
  Future<bool> approvePayment(String paymentId);
  Future<bool> rejectPayment(String paymentId, String reason);

  // Tutoring
  Future<List<Tutor>> fetchTutors();
  Future<List<TimeSlot>> fetchAvailableSlots(String tutorId, DateTime date);
  Future<bool> bookTutorSession({
    required String tutorId,
    required DateTime startTime,
    required int durationMinutes,
  });

  // Team Training
  Future<List<TrainingProgram>> fetchTrainingPrograms();
  Future<bool> enrollTeamInProgram(String programId, List<String> userIds);

  // Ebooks
  Future<List<Ebook>> fetchEbooks();
  Future<bool> downloadEbook(String ebookId);

  // Affiliate
  Future<List<Affiliate>> fetchAffiliates();
  Future<Map<String, dynamic>> getAffiliateStats(String affiliateId);

  // Reports
  Future<Map<String, dynamic>> generateSalesReport(String period);
  Future<Map<String, dynamic>> generateEnrollmentReport(String period);
}
