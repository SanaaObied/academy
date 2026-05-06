import '../models/models.dart';

abstract class AcademyApi {
  Future<UserProfile> login({required String email, required String password});
  Future<List<Course>> fetchCourses();
  Future<List<Bundle>> fetchBundles();
  Future<List<ScheduleItem>> fetchSchedule();
}
