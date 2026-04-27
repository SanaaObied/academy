class Lesson {
  const Lesson({required this.title, required this.durationMinutes});

  final String title;
  final int durationMinutes;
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
  });

  final String id;
  final String title;
  final String instructor;
  final String category;
  final String description;
  final List<Lesson> lessons;
  final double rating;
  final double progress;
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
  });

  final String id;
  final String name;
  final String email;
  final int learningHours;
  final int completedCourses;
}

