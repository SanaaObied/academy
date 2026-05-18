import 'package:flutter/material.dart';
import '../../theme/admin_dashboard_theme.dart';

import 'package:academy_flutter/src/models/models.dart';
import 'dart:math' as math;

class WithdrawalCard extends StatelessWidget {
  const WithdrawalCard({required this.courses, this.compact = false, Key? key})
    : super(key: key);

  final List<Course> courses;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AdminDashboardTheme ds = context.adminDashTheme;
    final Course topCourse =
        courses.isEmpty
            ? const Course(
              id: 'x',
              title: 'Mathew Anderson',
              instructor: 'instructor@example.com',
              category: '',
              subcategory: '',
              description: '',
              lessons: <Lesson>[],
              rating: 0,
              progress: 0,
            )
            : courses.first;

    return Padding(
      padding: EdgeInsets.all(compact ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'REQUESTED WITHDRAWAL',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ds.titleText,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: math.max(1, math.min(4, courses.length)),
              separatorBuilder: (_, __) => const Divider(height: 24),
              itemBuilder: (BuildContext context, int index) {
                final Course course =
                    courses.isEmpty
                        ? topCourse
                        : courses[index % courses.length];
                final double amount = 255 + (index * 65);
                return Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: compact ? 15 : 18,
                      backgroundColor: const Color(0xFFEFF2F8),
                      child: Text(
                        course.title.isEmpty
                            ? 'M'
                            : course.title[0].toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF24324A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            courses.isEmpty
                                ? 'Mathew Anderson'
                                : course.instructor,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            courses.isEmpty
                                ? 'Email: instructor@example.com'
                                : course.category,
                            style: TextStyle(fontSize: 11, color: ds.mutedText),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          '\$${amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Requested withdrawal amount',
                          style: TextStyle(fontSize: 10, color: ds.mutedText),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
