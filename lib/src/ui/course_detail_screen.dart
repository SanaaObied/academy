import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/academy_controller.dart';

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({
    super.key,
    required this.controller,
    required this.course,
  });

  final AcademyController controller;
  final Course course;

  @override
  Widget build(BuildContext context) {
    final bool enrolled = controller.isEnrolled(course.id);
    final bool downloaded = controller.isDownloaded(course.id);

    return Scaffold(
      appBar: AppBar(title: Text(course.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(course.instructor, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(course.description),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Chip(label: Text(course.category)),
              const SizedBox(width: 8),
              Chip(label: Text('Rating ${course.rating.toStringAsFixed(1)}')),
            ],
          ),
          const SizedBox(height: 16),
          Text('Course Lessons', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...course.lessons.map(
            (Lesson lesson) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.play_circle_outline),
              title: Text(lesson.title),
              subtitle: Text('${lesson.durationMinutes} min'),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => controller.toggleEnrollment(course.id),
            icon: Icon(enrolled ? Icons.check : Icons.school_outlined),
            label: Text(enrolled ? 'Enrolled' : 'Enroll Now'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: enrolled ? () => controller.toggleDownload(course.id) : null,
            icon: Icon(downloaded ? Icons.download_done : Icons.download_outlined),
            label: Text(downloaded ? 'Saved on this device' : 'Download for offline use'),
          ),
        ],
      ),
    );
  }
}
