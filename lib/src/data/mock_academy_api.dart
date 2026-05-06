import 'dart:async';

import '../models/models.dart';
import 'academy_api.dart';

class MockAcademyApi implements AcademyApi {
  @override
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (email.isEmpty || password.length < 4) {
      throw Exception('Please provide a valid email and password.');
    }

    return UserProfile(
      id: 'u-01',
      name: 'John Doe',
      email: email,
      learningHours: 120,
      completedCourses: 6,
      role: email.toLowerCase() == 'admin@academy.test' ? 'admin' : 'user',
    );
  }

  @override
  Future<List<Course>> fetchCourses() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return <Course>[
      Course(
        id: 'c-blender',
        title: 'Complete Blender Creator: Learn 3D Modelling',
        instructor: 'John Doe',
        category: '3D Design',
        description:
            'Create 3D assets and scenes with a project-based workflow.',
        lessons: <Lesson>[
          Lesson(
            id: 'l-install',
            title: 'Install and Overview',
            durationMinutes: 0,
          ),
          Lesson(id: 'l-objects', title: 'Adding Objects', durationMinutes: 0),
          Lesson(id: 'l-transforms', title: 'Transforms', durationMinutes: 0),
          Lesson(
            id: 'l-first-model',
            title: 'Your First Model',
            durationMinutes: 0,
          ),
          Lesson(
            id: 'l-materials',
            title: 'Materials Basics',
            durationMinutes: 0,
          ),
          Lesson(
            id: 'l-lighting',
            title: 'Lighting and Render',
            durationMinutes: 0,
          ),
        ],
        sections: <CourseSection>[
          CourseSection(
            id: 'sec-1',
            title: 'Getting Going in Blender v2.8',
            durationLabel: '00:48:29',
            lessons: <Lesson>[
              Lesson(
                id: 'l-install',
                title: 'Install and Overview',
                durationMinutes: 0,
              ),
              Lesson(
                id: 'l-objects',
                title: 'Adding Objects',
                durationMinutes: 0,
              ),
              Lesson(
                id: 'l-transforms',
                title: 'Transforms',
                durationMinutes: 0,
              ),
            ],
          ),
          CourseSection(
            id: 'sec-2',
            title: 'Your First 3D Model in Blender',
            durationLabel: '00:32:25',
            lessons: <Lesson>[
              Lesson(
                id: 'l-first-model',
                title: 'Your First Model',
                durationMinutes: 0,
              ),
              Lesson(
                id: 'l-materials',
                title: 'Materials Basics',
                durationMinutes: 0,
              ),
            ],
          ),
          CourseSection(
            id: 'sec-3',
            title: 'Continuing Your GameDev Journey',
            durationLabel: '00:09:03',
            lessons: <Lesson>[
              Lesson(
                id: 'l-lighting',
                title: 'Lighting and Render',
                durationMinutes: 0,
              ),
            ],
          ),
        ],
        liveClassAt: DateTime(2023, 11, 27, 6, 9),
        liveClassUrl: 'https://zoom.us/j/1234567890',
        rating: 4.2,
        progress: 0.0,
        imageUrl:
            'https://images.unsplash.com/photo-1633419461186-7d40a38105ec?w=700&h=500&fit=crop',
        price: 'Free',
      ),
      Course(
        id: 'c-illustrator',
        title: 'Adobe Illustrator CC - Essentials',
        instructor: 'Rosalie Ruth',
        category: 'Graphic Design',
        description: 'Learn the core Illustrator tools from scratch.',
        lessons: <Lesson>[
          Lesson(id: 'l-ai-1', title: 'Workspace Basics', durationMinutes: 35),
          Lesson(id: 'l-ai-2', title: 'Vector Tools', durationMinutes: 40),
          Lesson(id: 'l-ai-3', title: 'Export Workflow', durationMinutes: 30),
        ],
        rating: 5.0,
        progress: 0.0,
        imageUrl:
            'https://images.unsplash.com/photo-1574717024653-61fd2cf4d44d?w=700&h=500&fit=crop',
        price: '12',
      ),
      Course(
        id: 'c-guitar',
        title: 'Complete Guitar Lessons System',
        instructor: 'John Doe',
        category: 'Music',
        description: 'Step-by-step guitar program for beginners.',
        lessons: <Lesson>[
          Lesson(id: 'l-g-1', title: 'Chord Basics', durationMinutes: 28),
          Lesson(id: 'l-g-2', title: 'Rhythm Practice', durationMinutes: 30),
          Lesson(id: 'l-g-3', title: 'Simple Songs', durationMinutes: 35),
        ],
        rating: 1.0,
        progress: 0.0,
        imageUrl:
            'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?w=700&h=500&fit=crop',
        price: '12',
      ),
      Course(
        id: 'c-wordpress',
        title: 'WordPress Theme Development with Bootstrap',
        instructor: 'John Doe',
        category: 'Web Design',
        description: 'Build modern WordPress themes with Bootstrap framework.',
        lessons: <Lesson>[
          Lesson(id: 'l-wp-1', title: 'Theme Setup', durationMinutes: 30),
          Lesson(
            id: 'l-wp-2',
            title: 'Bootstrap Integration',
            durationMinutes: 45,
          ),
          Lesson(id: 'l-wp-3', title: 'Dynamic Templates', durationMinutes: 40),
        ],
        rating: 4.0,
        progress: 0.0,
        imageUrl:
            'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=700&h=500&fit=crop',
        price: '10',
      ),
    ];
  }

  @override
  Future<List<Bundle>> fetchBundles() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const <Bundle>[
      Bundle(
        id: 'b-1',
        title: 'Complete Solution',
        price: '500',
        imageUrl:
            'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=700&h=500&fit=crop',
      ),
      Bundle(
        id: 'b-2',
        title: 'Complete study for Vue JS',
        price: '320',
        imageUrl:
            'https://images.unsplash.com/photo-1519389950473-47ba0277781c?w=700&h=500&fit=crop',
      ),
      Bundle(
        id: 'b-3',
        title: 'Complete Wordpress development',
        price: '400',
        imageUrl:
            'https://images.unsplash.com/photo-1552664730-d307ca884978?w=700&h=500&fit=crop',
      ),
      Bundle(
        id: 'b-4',
        title: 'Web design and web development',
        price: '300',
        imageUrl:
            'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=700&h=500&fit=crop',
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
        title: 'Live Blender Q&A Session',
        courseTitle: 'Complete Blender Creator: Learn 3D Modelling',
        startAt: DateTime(now.year, now.month, now.day, 18, 30),
        durationMinutes: 90,
      ),
      ScheduleItem(
        id: 's-2',
        title: 'Mentor Q&A Session',
        courseTitle: 'Adobe Illustrator CC - Essentials',
        startAt: now.add(const Duration(days: 1, hours: 2)),
        durationMinutes: 60,
      ),
      ScheduleItem(
        id: 's-3',
        title: 'Weekly Revision',
        courseTitle: 'WordPress Theme Development with Bootstrap',
        startAt: now.add(const Duration(days: 2, hours: 1)),
        durationMinutes: 45,
      ),
    ];
  }
}
