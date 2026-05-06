import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../state/academy_controller.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({
    super.key,
    required this.controller,
    required this.course,
  });

  final AcademyController controller;
  final Course course;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  int _activeTab = 0;
  final Set<String> _expandedSections = <String>{};

  Course get _course => widget.course;

  @override
  Widget build(BuildContext context) {
    final int completed = widget.controller.completedLessonsFor(_course);
    final int total = _course.lessons.length;
    final double progress = widget.controller.progressFor(_course);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF2F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF2F5),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
        ),
        title: Row(
          children: <Widget>[
            const SizedBox(
              width: 24,
              height: 24,
              child: Image(
                image: AssetImage('assets/logo.png'),
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              'academy',
              style: TextStyle(
                color: Color(0xFF222222),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF333333)),
            onSelected: (String value) async {
              if (value == 'share') {
                final Uri uri = Uri.parse(
                  _course.liveClassUrl ??
                      'https://example.com/course/${_course.id}',
                );
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            itemBuilder:
                (BuildContext context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'details',
                    child: Text('Course Details'),
                  ),
                  PopupMenuItem<String>(
                    value: 'share',
                    child: Text('Share this Course'),
                  ),
                ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _course.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  color: const Color(0xFF6D4BF5),
                  backgroundColor: const Color(0xFFE9ECEF),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('${(progress * 100).round()}% Complete'),
                    Text('$completed/$total'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _tabButton(
                  label: 'Lessons',
                  icon: Icons.menu_book,
                  active: _activeTab == 0,
                  onTap: () => setState(() => _activeTab = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tabButton(
                  label: 'Live Class',
                  icon: Icons.add_box,
                  active: _activeTab == 1,
                  onTap: () => setState(() => _activeTab = 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tabButton(
                  label: 'Forum',
                  icon: Icons.forum_outlined,
                  active: _activeTab == 2,
                  onTap: () => setState(() => _activeTab = 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_activeTab == 0) _buildLessonsTab(),
          if (_activeTab == 1) _buildLiveClassTab(context),
          if (_activeTab == 2) _buildForumTab(),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient:
              active
                  ? const LinearGradient(
                    colors: <Color>[Color(0xFF6A4EEB), Color(0xFF6E48F5)],
                  )
                  : null,
          color: active ? null : const Color(0xFFEFF2F5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 20,
              color: active ? Colors.white : const Color(0xFF2A2A2A),
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : const Color(0xFF2A2A2A),
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonsTab() {
    final List<CourseSection> sections =
        _course.sections.isEmpty
            ? <CourseSection>[
              CourseSection(
                id: 'default',
                title: 'Course Lessons',
                durationLabel: '00:00:00',
                lessons: _course.lessons,
              ),
            ]
            : _course.sections;

    return Column(
      children: sections
          .map((CourseSection section) {
            final bool expanded = _expandedSections.contains(section.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          section.title,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF666666),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (expanded) {
                              _expandedSections.remove(section.id);
                            } else {
                              _expandedSections.add(section.id);
                            }
                          });
                        },
                        icon: Icon(
                          expanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 140,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD8E3F2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          section.durationLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF3971D8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 140,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECDDCB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${section.lessons.length} Lessons',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF8B7157),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (expanded) ...<Widget>[
                    const SizedBox(height: 10),
                    ...section.lessons.map((Lesson lesson) {
                      final bool done = widget.controller.isLessonCompleted(
                        lesson.id,
                      );
                      return InkWell(
                        onTap:
                            () => widget.controller.toggleLessonCompleted(
                              lesson.id,
                            ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                done
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                color:
                                    done
                                        ? const Color(0xFF6D4BF5)
                                        : const Color(0xFF232323),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      lesson.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF2C3642),
                                      ),
                                    ),
                                    const Text(
                                      '00:00',
                                      style: TextStyle(
                                        color: Color(0xFF858585),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            );
          })
          .toList(growable: false),
    );
  }

  Widget _buildLiveClassTab(BuildContext context) {
    final DateTime? liveAt = _course.liveClassAt;
    final String dateText =
        liveAt == null
            ? 'No live class schedule yet'
            : '${_formatTime(liveAt)} : ${_formatDate(liveAt)}';

    return Column(
      children: <Widget>[
        const SizedBox(height: 18),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.calendar_month_outlined, color: Color(0xFF64748B)),
            SizedBox(width: 8),
            Text(
              'Zoom live class schedule',
              style: TextStyle(fontSize: 16, color: Color(0xFF2C3642)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          dateText,
          style: const TextStyle(
            fontSize: 22,
            color: Color(0xFF2C3642),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Container(height: 42, color: const Color(0xFFB9D6E2)),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () async {
            final String? url = _course.liveClassUrl;
            if (url == null || url.isEmpty) {
              return;
            }
            final Uri uri = Uri.parse(url);
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          },
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF6D4BF5),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.videocam, color: Colors.black),
          label: const Text(
            'Join live zoom class',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildForumTab() {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.centerLeft,
                child: const Text(
                  'Search questions...',
                  style: TextStyle(color: Color(0xFFB0B0B0), fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 52,
              width: 96,
              decoration: BoxDecoration(
                color: const Color(0xFF6D4BF5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.search, color: Colors.white, size: 32),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              '0 Questions in this course. ',
              style: TextStyle(fontSize: 16, color: Color(0xFF1E1E1E)),
            ),
            Text(
              'Ask a new question',
              style: TextStyle(fontSize: 16, color: Color(0xFF7D5BFF)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(color: Color(0xFFD4D6DA)),
      ],
    );
  }

  String _formatTime(DateTime value) {
    final int hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final String minute = value.minute.toString().padLeft(2, '0');
    final String amPm = value.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:$minute $amPm';
  }

  String _formatDate(DateTime value) {
    const List<String> days = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${days[value.weekday - 1]}, ${value.day.toString().padLeft(2, '0')} ${months[value.month - 1]} ${value.year}';
  }
}
