class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.durationMinutes,
  });

  final String id;
  final String title;
  final int durationMinutes;
}

class CourseSection {
  const CourseSection({
    required this.id,
    required this.title,
    required this.durationLabel,
    required this.lessons,
  });

  final String id;
  final String title;
  final String durationLabel;
  final List<Lesson> lessons;
}

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.instructor,
    required this.category,
    required this.description,
    required this.lessons,
    required this.rating,
    required this.progress,
    this.imageUrl,
    this.price,
    this.sections = const <CourseSection>[],
    this.liveClassAt,
    this.liveClassUrl,
  });

  final String id;
  final String title;
  final String instructor;
  final String category;
  final String description;
  final List<Lesson> lessons;
  final double rating;
  final double progress;
  final String? imageUrl;
  final String? price;
  final List<CourseSection> sections;
  final DateTime? liveClassAt;
  final String? liveClassUrl;
}

class Bundle {
  const Bundle({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String price;
  final String imageUrl;
}

class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.title,
    required this.courseTitle,
    required this.startAt,
    required this.durationMinutes,
  });

  final String id;
  final String title;
  final String courseTitle;
  final DateTime startAt;
  final int durationMinutes;
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.learningHours,
    required this.completedCourses,
    this.role = 'user',
  });

  final String id;
  final String name;
  final String email;
  final int learningHours;
  final int completedCourses;
  final String role;
}
