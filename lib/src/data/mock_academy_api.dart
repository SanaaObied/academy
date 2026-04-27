import 'dart:async';

import '../models/models.dart';
import 'academy_api.dart';

class MockAcademyApi implements AcademyApi {
  @override
  Future<UserProfile> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (email.isEmpty || password.length < 4) {
      throw Exception('Please provide a valid email and password.');
    }

    return UserProfile(
      id: 'u-01',
      name: 'Student Demo',
      email: email,
      learningHours: 120,
      completedCourses: 6,
    );
  }

  @override
  Future<List<Course>> fetchCourses() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return const <Course>[
      Course(
        id: 'c-flutter',
        title: 'Flutter Mobile Development',
        instructor: 'Maya Ibrahim',
        category: 'Mobile',
        description: 'Build modern Android and iOS apps with Flutter and Dart.',
        lessons: <Lesson>[
          Lesson(title: 'Widgets and Layout', durationMinutes: 45),
          Lesson(title: 'State Management Basics', durationMinutes: 50),
          Lesson(title: 'Navigation and Routing', durationMinutes: 40),
        ],
        rating: 4.8,
        progress: 0.65,
      ),
      Course(
        id: 'c-uiux',
        title: 'UI/UX for Product Teams',
        instructor: 'Khaled Omar',
        category: 'Design',
        description: 'Design better products using user-centered UX practices.',
        lessons: <Lesson>[
          Lesson(title: 'UX Research Essentials', durationMinutes: 30),
          Lesson(title: 'Wireframes to Prototypes', durationMinutes: 55),
          Lesson(title: 'Design Handoff', durationMinutes: 35),
        ],
        rating: 4.6,
        progress: 0.30,
      ),
      Course(
        id: 'c-python',
        title: 'Python for Data Analysis',
        instructor: 'Sara Yassin',
        category: 'Data',
        description: 'Analyze data and automate workflows with Python.',
        lessons: <Lesson>[
          Lesson(title: 'NumPy and Pandas', durationMinutes: 60),
          Lesson(title: 'Data Cleaning', durationMinutes: 50),
          Lesson(title: 'Visualization Basics', durationMinutes: 40),
        ],
        rating: 4.7,
        progress: 0.80,
      ),
      Course(
        id: 'c-devops',
        title: 'DevOps Foundations',
        instructor: 'Amr Hassan',
        category: 'Cloud',
        description: 'Learn CI/CD, containers, and deployment fundamentals.',
        lessons: <Lesson>[
          Lesson(title: 'CI/CD Pipelines', durationMinutes: 45),
          Lesson(title: 'Docker Essentials', durationMinutes: 50),
          Lesson(title: 'Monitoring and Logs', durationMinutes: 35),
        ],
        rating: 4.5,
        progress: 0.10,
      ),
    ];
  }

  @override
  Future<List<ScheduleItem>> fetchSchedule() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final DateTime now = DateTime.now();

    return <ScheduleItem>[
      ScheduleItem(
        id: 's-1',
        title: 'Live Lab: State Management',
        courseTitle: 'Flutter Mobile Development',
        startAt: DateTime(now.year, now.month, now.day, 18, 30),
        durationMinutes: 90,
      ),
      ScheduleItem(
        id: 's-2',
        title: 'Mentor Q&A Session',
        courseTitle: 'Python for Data Analysis',
        startAt: now.add(const Duration(days: 1, hours: 2)),
        durationMinutes: 60,
      ),
      ScheduleItem(
        id: 's-3',
        title: 'Weekly Revision',
        courseTitle: 'UI/UX for Product Teams',
        startAt: now.add(const Duration(days: 2, hours: 1)),
        durationMinutes: 45,
      ),
    ];
  }
}

