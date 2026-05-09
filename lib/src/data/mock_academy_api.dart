import 'dart:async';

import '../models/models.dart';
import 'academy_api.dart';

class MockAcademyApi implements AcademyApi {
  final List<Course> _createdCourses = <Course>[];
  final Map<String, List<Lesson>> _createdLessons = <String, List<Lesson>>{};
  final List<UserProfile> _createdStudents = <UserProfile>[];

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
      name: email.toLowerCase() == 'admin@academy.com' ? 'Admin' : 'Student',
      email: email,
      learningHours: 120,
      completedCourses: 6,
      role: email.toLowerCase() == 'admin@academy.com' ? 'admin' : 'user',
      photoUrl: 'https://robohash.org/johndoe.png?size=150x150',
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
        subcategory: 'Blender',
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
        subcategory: 'Adobe Illustrator',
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
        subcategory: 'Guitar',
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
        subcategory: 'WordPress',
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
      ..._createdCourses,
    ];
  }

  @override
  Future<Course> createCourse(Course course) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    _createdCourses.insert(0, course);
    return course;
  }

  @override
  Future<Lesson> createLesson({
    required String courseId,
    required Lesson lesson,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!_createdLessons.containsKey(courseId)) {
      _createdLessons[courseId] = <Lesson>[];
    }
    _createdLessons[courseId]!.insert(0, lesson);
    return lesson;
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

  @override
  Future<List<UserProfile>> fetchAllUsers() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return <UserProfile>[
      const UserProfile(
        id: 'u-01',
        name: 'John Doe',
        email: 'john@academy.test',
        learningHours: 120,
        completedCourses: 6,
        role: 'admin',
      ),
      const UserProfile(
        id: 'u-02',
        name: 'Rosalie Ruth',
        email: 'rosalie@academy.test',
        learningHours: 85,
        completedCourses: 4,
        role: 'user',
      ),
      const UserProfile(
        id: 'u-03',
        name: 'Sarah Smith',
        email: 'sarah@academy.test',
        learningHours: 45,
        completedCourses: 2,
        role: 'user',
      ),
      const UserProfile(
        id: 'u-04',
        name: 'Mike Johnson',
        email: 'mike@academy.test',
        learningHours: 200,
        completedCourses: 10,
        role: 'user',
      ),
      const UserProfile(
        id: 'u-05',
        name: 'Emma Wilson',
        email: 'emma@academy.test',
        learningHours: 60,
        completedCourses: 3,
        role: 'user',
      ),
      ..._createdStudents,
    ];
  }

  @override
  Future<UserProfile> createStudent({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final UserProfile newStudent = UserProfile(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      name: '$firstName $lastName',
      email: email,
      learningHours: 0,
      completedCourses: 0,
      role: 'user',
    );

    _createdStudents.insert(0, newStudent);
    return newStudent;
  }

  @override
  Future<bool> enrollStudent({
    required String userId,
    required String courseId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    return true;
  }

  @override
  Future<bool> updateUserRole(String userId, String role) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return true;
  }

  @override
  Future<bool> deactivateUser(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return true;
  }

  @override
  Future<List<Message>> fetchMessages() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final DateTime now = DateTime.now();
    return <Message>[
      Message(
        id: 'm-1',
        senderId: 'u-02',
        senderName: 'Rosalie Ruth',
        content: 'Hi, I have a question about the latest course material.',
        sentAt: now.subtract(const Duration(hours: 2)),
        isRead: true,
      ),
      Message(
        id: 'm-2',
        senderId: 'u-03',
        senderName: 'Sarah Smith',
        content: 'Can you help me with the assignment?',
        sentAt: now.subtract(const Duration(hours: 5)),
        isRead: false,
      ),
      Message(
        id: 'm-3',
        senderId: 'u-04',
        senderName: 'Mike Johnson',
        content: 'Thank you for the excellent course!',
        sentAt: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];
  }

  @override
  Future<Message> sendMessage({
    required String recipientId,
    required String content,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return Message(
      id: 'msg-new',
      senderId: 'u-01',
      senderName: 'You',
      content: content,
      sentAt: DateTime.now(),
      isRead: false,
    );
  }

  @override
  Future<List<PaymentRequest>> fetchPaymentRequests() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final DateTime now = DateTime.now();
    return <PaymentRequest>[
      PaymentRequest(
        id: 'pay-1',
        userId: 'u-02',
        userName: 'Rosalie Ruth',
        amount: '\$255',
        status: 'pending',
        createdAt: now.subtract(const Duration(days: 2)),
        courseTitle: '3D Design',
      ),
      PaymentRequest(
        id: 'pay-2',
        userId: 'u-03',
        userName: 'Sarah Smith',
        amount: '\$320',
        status: 'pending',
        createdAt: now.subtract(const Duration(days: 1)),
        courseTitle: 'Web Development',
      ),
      PaymentRequest(
        id: 'pay-3',
        userId: 'u-04',
        userName: 'Mike Johnson',
        amount: '\$385',
        status: 'approved',
        createdAt: now.subtract(const Duration(days: 5)),
        courseTitle: 'Music Production',
      ),
    ];
  }

  @override
  Future<bool> approvePayment(String paymentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return true;
  }

  @override
  Future<bool> rejectPayment(String paymentId, String reason) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    return true;
  }

  @override
  Future<List<Tutor>> fetchTutors() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return <Tutor>[
      const Tutor(
        id: 't-1',
        name: 'John Doe',
        specialty: 'Web Development',
        rating: 4.9,
        hourlyRate: '\$50',
        experience: '7+ years',
      ),
      const Tutor(
        id: 't-2',
        name: 'Rosalie Ruth',
        specialty: 'Graphic Design',
        rating: 4.8,
        hourlyRate: '\$45',
        experience: '5+ years',
      ),
      const Tutor(
        id: 't-3',
        name: 'Sarah Smith',
        specialty: '3D Modeling',
        rating: 4.7,
        hourlyRate: '\$55',
        experience: '6+ years',
      ),
      const Tutor(
        id: 't-4',
        name: 'Mike Johnson',
        specialty: 'Music Production',
        rating: 4.9,
        hourlyRate: '\$60',
        experience: '8+ years',
      ),
    ];
  }

  @override
  Future<List<TimeSlot>> fetchAvailableSlots(
    String tutorId,
    DateTime date,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return <TimeSlot>[
      TimeSlot(
        id: 'slot-1',
        startTime: DateTime(date.year, date.month, date.day, 10, 0),
        endTime: DateTime(date.year, date.month, date.day, 11, 0),
        isAvailable: true,
      ),
      TimeSlot(
        id: 'slot-2',
        startTime: DateTime(date.year, date.month, date.day, 11, 30),
        endTime: DateTime(date.year, date.month, date.day, 12, 30),
        isAvailable: true,
      ),
      TimeSlot(
        id: 'slot-3',
        startTime: DateTime(date.year, date.month, date.day, 14, 0),
        endTime: DateTime(date.year, date.month, date.day, 15, 0),
        isAvailable: false,
      ),
      TimeSlot(
        id: 'slot-4',
        startTime: DateTime(date.year, date.month, date.day, 15, 30),
        endTime: DateTime(date.year, date.month, date.day, 16, 30),
        isAvailable: true,
      ),
    ];
  }

  @override
  Future<bool> bookTutorSession({
    required String tutorId,
    required DateTime startTime,
    required int durationMinutes,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    return true;
  }

  @override
  Future<List<TrainingProgram>> fetchTrainingPrograms() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return <TrainingProgram>[
      const TrainingProgram(
        id: 'tp-1',
        title: 'Web Development Bootcamp',
        description:
            'Intensive 6-week program covering React, Node.js, and MongoDB.',
        duration: 42,
        price: '\$1,200',
        maxParticipants: 30,
      ),
      const TrainingProgram(
        id: 'tp-2',
        title: 'UI/UX Design Bootcamp',
        description: 'Comprehensive design thinking and prototyping course.',
        duration: 30,
        price: '\$800',
        maxParticipants: 25,
      ),
      const TrainingProgram(
        id: 'tp-3',
        title: 'Data Science Bootcamp',
        description: 'Python, machine learning, and data visualization.',
        duration: 56,
        price: '\$1,500',
        maxParticipants: 20,
      ),
    ];
  }

  @override
  Future<bool> enrollTeamInProgram(
    String programId,
    List<String> userIds,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    return true;
  }

  @override
  Future<List<Ebook>> fetchEbooks() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return <Ebook>[
      const Ebook(
        id: 'eb-1',
        title: 'Web Development Guide',
        author: 'John Doe',
        category: 'Web Development',
        fileUrl: 'assets/ebooks/web-dev-guide.pdf',
        downloadCount: 1250,
        pages: 324,
      ),
      const Ebook(
        id: 'eb-2',
        title: 'Graphic Design Principles',
        author: 'Rosalie Ruth',
        category: 'Design',
        fileUrl: 'assets/ebooks/design-principles.pdf',
        downloadCount: 890,
        pages: 256,
      ),
      const Ebook(
        id: 'eb-3',
        title: 'Blender 3D Modeling',
        author: 'Sarah Smith',
        category: '3D Design',
        fileUrl: 'assets/ebooks/blender-modeling.pdf',
        downloadCount: 567,
        pages: 412,
      ),
      const Ebook(
        id: 'eb-4',
        title: 'Music Production Essentials',
        author: 'Mike Johnson',
        category: 'Music',
        fileUrl: 'assets/ebooks/music-production.pdf',
        downloadCount: 432,
        pages: 198,
      ),
    ];
  }

  @override
  Future<bool> downloadEbook(String ebookId) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return true;
  }

  @override
  Future<List<Affiliate>> fetchAffiliates() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return <Affiliate>[
      const Affiliate(
        id: 'aff-1',
        name: 'John Partner',
        email: 'john@partner.com',
        totalCommission: 4500.50,
        referrals: 45,
        status: 'active',
      ),
      const Affiliate(
        id: 'aff-2',
        name: 'Sarah Marketing',
        email: 'sarah@partner.com',
        totalCommission: 3200.75,
        referrals: 32,
        status: 'active',
      ),
      const Affiliate(
        id: 'aff-3',
        name: 'Mike Sales',
        email: 'mike@partner.com',
        totalCommission: 5100.00,
        referrals: 51,
        status: 'active',
      ),
    ];
  }

  @override
  Future<Map<String, dynamic>> getAffiliateStats(String affiliateId) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return <String, dynamic>{
      'totalCommission': 4500.50,
      'monthlyCommission': 850.25,
      'referrals': 45,
      'conversionRate': 12.5,
      'payouts': 15,
      'pendingAmount': 250.75,
      'status': 'active',
    };
  }

  @override
  Future<Map<String, dynamic>> generateSalesReport(String period) async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    return <String, dynamic>{
      'period': period,
      'totalSales': 45000,
      'totalRevenue': 45000,
      'courseSales': 12000,
      'bundleSales': 18000,
      'bootcampSales': 15000,
      'topCourse': 'Complete Blender Creator',
      'topCourseRevenue': 5000,
    };
  }

  @override
  Future<Map<String, dynamic>> generateEnrollmentReport(String period) async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    return <String, dynamic>{
      'period': period,
      'totalEnrollments': 234,
      'newEnrollments': 45,
      'completionRate': 67.5,
      'averageProgress': 42.3,
      'totalStudents': 198,
      'activeStudents': 156,
    };
  }
}
