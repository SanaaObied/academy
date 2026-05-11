class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.durationMinutes,
    this.type = 'YouTube Video',
    this.section = 'Getting Started With This Course',
    this.videoUrl = '',
    this.thumbnailUrl = '',
    this.captionUrl = '',
    this.summary = '',
    this.isFree = false,
  });

  final String id;
  final String title;
  final int durationMinutes;
  final String type;
  final String section;
  final String videoUrl;
  final String thumbnailUrl;
  final String captionUrl;
  final String summary;
  final bool isFree;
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
    required this.subcategory,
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
  final String subcategory;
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
    this.photoUrl,
    this.biography,
    this.facebookLink,
    this.twitterLink,
    this.linkedinLink,
  });

  final String id;
  final String name;
  final String email;
  final int learningHours;
  final int completedCourses;
  final String role;
  final String? photoUrl;
  final String? biography;
  final String? facebookLink;
  final String? twitterLink;
  final String? linkedinLink;
}

class Message {
  const Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.sentAt,
    this.isRead = false,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime sentAt;
  final bool isRead;
}

class PaymentRequest {
  const PaymentRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.courseTitle = 'Course Enrollment',
  });

  final String id;
  final String userId;
  final String userName;
  final String amount;
  final String status; // 'pending', 'approved', 'rejected'
  final DateTime createdAt;
  final String courseTitle;
}

class Tutor {
  const Tutor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.hourlyRate,
    this.experience = '3+ years',
    this.imageUrl,
  });

  final String id;
  final String name;
  final String specialty;
  final double rating;
  final String hourlyRate;
  final String experience;
  final String? imageUrl;
}

class TimeSlot {
  const TimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAvailable;
}

class TrainingProgram {
  const TrainingProgram({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    required this.price,
    this.maxParticipants = 50,
  });

  final String id;
  final String title;
  final String description;
  final int duration; // in days
  final String price;
  final int maxParticipants;
}

class Ebook {
  const Ebook({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.fileUrl,
    this.downloadCount = 0,
    this.pages = 0,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String fileUrl;
  final int downloadCount;
  final int pages;
}

class Affiliate {
  const Affiliate({
    required this.id,
    required this.name,
    required this.email,
    required this.totalCommission,
    required this.referrals,
    this.status = 'active',
  });

  final String id;
  final String name;
  final String email;
  final double totalCommission;
  final int referrals;
  final String status;
}
