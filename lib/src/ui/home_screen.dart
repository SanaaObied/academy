import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/academy_controller.dart';
import 'course_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AcademyController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? child) {
        final List<Widget> pages = <Widget>[
          _CoursesTab(
            controller: widget.controller,
            query: _query,
            onQueryChanged: (String value) => setState(() => _query = value),
          ),
          _ScheduleTab(controller: widget.controller),
          _ProfileTab(controller: widget.controller),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Academy'),
            actions: <Widget>[
              IconButton(
                onPressed: widget.controller.isLoading
                    ? null
                    : widget.controller.refreshData,
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh content',
              ),
            ],
          ),
          body: pages[_currentIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            destinations: const <NavigationDestination>[
              NavigationDestination(icon: Icon(Icons.school), label: 'Courses'),
              NavigationDestination(icon: Icon(Icons.event), label: 'Schedule'),
              NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
            ],
            onDestinationSelected: (int index) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        );
      },
    );
  }
}

class _CoursesTab extends StatelessWidget {
  const _CoursesTab({
    required this.controller,
    required this.query,
    required this.onQueryChanged,
  });

  final AcademyController controller;
  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final String normalizedQuery = query.trim().toLowerCase();
    final List<Course> visibleCourses = controller.courses.where((Course course) {
      if (normalizedQuery.isEmpty) {
        return true;
      }
      return course.title.toLowerCase().contains(normalizedQuery) ||
          course.category.toLowerCase().contains(normalizedQuery);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search courses...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: onQueryChanged,
        ),
        const SizedBox(height: 12),
        Text('Available courses: ${visibleCourses.length}'),
        const SizedBox(height: 8),
        ...visibleCourses.map(
          (Course course) => Card(
            child: ListTile(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => CourseDetailScreen(
                      controller: controller,
                      course: course,
                    ),
                  ),
                );
              },
              title: Text(course.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('${course.instructor} - ${course.category}'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: course.progress),
                ],
              ),
              trailing: Icon(
                controller.isDownloaded(course.id)
                    ? Icons.download_done
                    : controller.isEnrolled(course.id)
                        ? Icons.school
                        : Icons.chevron_right,
              ),
              isThreeLine: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({required this.controller});

  final AcademyController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.schedule.isEmpty) {
      return const Center(child: Text('No upcoming sessions yet.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.schedule.length,
      itemBuilder: (BuildContext context, int index) {
        final ScheduleItem session = controller.schedule[index];
        final DateTime dt = session.startAt;
        final String formatted =
            '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

        return Card(
          child: ListTile(
            leading: const Icon(Icons.video_call_outlined),
            title: Text(session.title),
            subtitle: Text(
              '${session.courseTitle}\n$formatted • ${session.durationMinutes} min',
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.controller});

  final AcademyController controller;

  @override
  Widget build(BuildContext context) {
    final UserProfile? user = controller.user;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(user.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(user.email),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: const Text('Completed Courses'),
            trailing: Text('${user.completedCourses}'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Learning Hours'),
            trailing: Text('${user.learningHours}h'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Enrolled Courses'),
            trailing: Text('${controller.enrolledCount}'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Offline Downloads'),
            trailing: Text('${controller.downloadedCount}'),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: controller.logout,
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
        ),
      ],
    );
  }
}

