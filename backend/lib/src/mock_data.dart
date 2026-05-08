Map<String, dynamic> mockUser(String email) => <String, dynamic>{
  'id': 'u-01',
  'name': email.toLowerCase() == 'admin@academy.com' ? 'Admin' : 'Student',
  'email': email,
  'learningHours': 120,
  'completedCourses': 6,
  'role': email.toLowerCase() == 'admin@academy.com' ? 'admin' : 'user',
};

List<Map<String, dynamic>> mockCourses() => <Map<String, dynamic>>[
  <String, dynamic>{
    'id': 'c-flutter',
    'title': 'Flutter Mobile Development',
    'instructor': 'Maya Ibrahim',
    'category': 'Mobile',
    'description': 'Build modern Android and iOS apps with Flutter and Dart.',
    'rating': 4.8,
    'progress': 0.65,
    'lessons': <Map<String, dynamic>>[
      <String, dynamic>{'title': 'Widgets and Layout', 'durationMinutes': 45},
      <String, dynamic>{
        'title': 'State Management Basics',
        'durationMinutes': 50,
      },
      <String, dynamic>{
        'title': 'Navigation and Routing',
        'durationMinutes': 40,
      },
    ],
  },
  <String, dynamic>{
    'id': 'c-uiux',
    'title': 'UI/UX for Product Teams',
    'instructor': 'Khaled Omar',
    'category': 'Design',
    'description': 'Design better products using user-centered UX practices.',
    'rating': 4.6,
    'progress': 0.30,
    'lessons': <Map<String, dynamic>>[
      <String, dynamic>{
        'title': 'UX Research Essentials',
        'durationMinutes': 30,
      },
      <String, dynamic>{
        'title': 'Wireframes to Prototypes',
        'durationMinutes': 55,
      },
      <String, dynamic>{'title': 'Design Handoff', 'durationMinutes': 35},
    ],
  },
  <String, dynamic>{
    'id': 'c-python',
    'title': 'Python for Data Analysis',
    'instructor': 'Sara Yassin',
    'category': 'Data',
    'description': 'Analyze data and automate workflows with Python.',
    'rating': 4.7,
    'progress': 0.80,
    'lessons': <Map<String, dynamic>>[
      <String, dynamic>{'title': 'NumPy and Pandas', 'durationMinutes': 60},
      <String, dynamic>{'title': 'Data Cleaning', 'durationMinutes': 50},
      <String, dynamic>{'title': 'Visualization Basics', 'durationMinutes': 40},
    ],
  },
  <String, dynamic>{
    'id': 'c-devops',
    'title': 'DevOps Foundations',
    'instructor': 'Amr Hassan',
    'category': 'Cloud',
    'description': 'Learn CI/CD, containers, and deployment fundamentals.',
    'rating': 4.5,
    'progress': 0.10,
    'lessons': <Map<String, dynamic>>[
      <String, dynamic>{'title': 'CI/CD Pipelines', 'durationMinutes': 45},
      <String, dynamic>{'title': 'Docker Essentials', 'durationMinutes': 50},
      <String, dynamic>{'title': 'Monitoring and Logs', 'durationMinutes': 35},
    ],
  },
];

List<Map<String, dynamic>> mockSchedule() {
  final DateTime now = DateTime.now();
  return <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 's-1',
      'title': 'Live Lab: State Management',
      'courseTitle': 'Flutter Mobile Development',
      'startAt':
          DateTime(now.year, now.month, now.day, 18, 30).toIso8601String(),
      'durationMinutes': 90,
    },
    <String, dynamic>{
      'id': 's-2',
      'title': 'Mentor Q&A Session',
      'courseTitle': 'Python for Data Analysis',
      'startAt': now.add(const Duration(days: 1, hours: 2)).toIso8601String(),
      'durationMinutes': 60,
    },
    <String, dynamic>{
      'id': 's-3',
      'title': 'Weekly Revision',
      'courseTitle': 'UI/UX for Product Teams',
      'startAt': now.add(const Duration(days: 2, hours: 1)).toIso8601String(),
      'durationMinutes': 45,
    },
  ];
}
