import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../state/academy_controller.dart';

class StudentCourseOpenScreen extends StatefulWidget {
  const StudentCourseOpenScreen({
    super.key,
    required this.controller,
    required this.course,
  });

  final AcademyController controller;
  final Course course;

  @override
  State<StudentCourseOpenScreen> createState() =>
      _StudentCourseOpenScreenState();
}

class _StudentCourseOpenScreenState extends State<StudentCourseOpenScreen> {
  _StudentCourseTab _activeTab = _StudentCourseTab.lessons;
  static final Map<String, List<_ForumQuestion>> _mockForumStore =
      <String, List<_ForumQuestion>>{};
  static const String _forumStoragePrefix = 'academy.forumQuestions.';

  late final TextEditingController _forumSearchController;
  String _forumQuery = '';

  bool get _isTablet => MediaQuery.of(context).size.width >= 700;

  double _sp(double mobile, double tablet) => _isTablet ? tablet : mobile;

  Course get _course => widget.course;

  List<_ForumQuestion> get _courseQuestions =>
      _mockForumStore.putIfAbsent(_course.id, () => <_ForumQuestion>[]);

  List<_ForumQuestion> get _filteredQuestions {
    final String query = _forumQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _courseQuestions;
    }
    return _courseQuestions
        .where(
          (_ForumQuestion item) =>
              item.title.toLowerCase().contains(query) ||
              item.body.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    _forumSearchController = TextEditingController();
    _restoreForumQuestions();
  }

  @override
  void dispose() {
    _forumSearchController.dispose();
    super.dispose();
  }

  List<Lesson> get _displayLessons {
    if (_course.lessons.isNotEmpty) {
      return _course.lessons;
    }
    return <Lesson>[
      Lesson(
        id: '${_course.id}-mock-lesson-1',
        title: 'Test Yourself',
        durationMinutes: 11,
      ),
    ];
  }

  int get _completedCount {
    return _displayLessons
        .where(
          (Lesson lesson) => widget.controller.isLessonCompleted(lesson.id),
        )
        .length;
  }

  int get _totalCount => _displayLessons.length;

  double get _progress {
    if (_totalCount == 0) {
      return 0;
    }
    return _completedCount / _totalCount;
  }

  String get _zoomUrl {
    final String raw = (_course.liveClassUrl ?? '').trim();
    if (raw.isEmpty) {
      return 'https://zoom.us/j/1234567890';
    }
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    return 'https://$raw';
  }

  Future<void> _openZoom() async {
    final Uri uri = Uri.parse(_zoomUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _handleMenuAction(String value) async {
    if (value == 'details') {
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Course Details'),
            content: Text(
              _course.description.isEmpty
                  ? 'No additional details are available for this course.'
                  : _course.description,
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
      return;
    }

    final Uri uri = Uri.parse(_zoomUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _toggleLesson(Lesson lesson) {
    widget.controller.toggleLessonCompleted(lesson.id);
    setState(() {});

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFE9E8EE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(
                width: 30,
                height: 30,
                child: Image(
                  image: AssetImage('assets/logo.png'),
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Course Progress Updated',
                style: TextStyle(color: Color(0xFF232323)),
              ),
            ],
          ),
        ),
      );
  }

  Future<void> _showAskQuestionDialog() async {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController messageController = TextEditingController();

    final bool? submitted = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Ask a new question'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Question title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: messageController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Details',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  return;
                }
                Navigator.of(context).pop(true);
              },
              child: const Text('Post question'),
            ),
          ],
        );
      },
    );

    if (!mounted || submitted != true) {
      titleController.dispose();
      messageController.dispose();
      return;
    }

    setState(() {
      _courseQuestions.insert(
        0,
        _ForumQuestion(
          id: '${_course.id}-${DateTime.now().microsecondsSinceEpoch}',
          title: titleController.text.trim(),
          body:
              messageController.text.trim().isEmpty
                  ? 'No additional details provided.'
                  : messageController.text.trim(),
          authorName: widget.controller.user?.name ?? 'Student',
          createdAt: DateTime.now(),
        ),
      );
    });

    await _persistForumQuestions();

    titleController.dispose();
    messageController.dispose();
  }

  Future<void> _persistForumQuestions() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String key = '$_forumStoragePrefix${_course.id}';
    final List<Map<String, dynamic>> encoded = _courseQuestions
        .map((_ForumQuestion question) => question.toJson())
        .toList(growable: false);
    await prefs.setString(key, jsonEncode(encoded));
  }

  Future<void> _restoreForumQuestions() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String key = '$_forumStoragePrefix${_course.id}';
    final String? raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return;
    }

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) {
        return;
      }

      final List<_ForumQuestion> restored = decoded
          .whereType<Map<String, dynamic>>()
          .map(_ForumQuestion.fromJson)
          .toList(growable: false);

      _mockForumStore[_course.id] = restored;
      if (mounted) {
        setState(() {});
      }
    } catch (_) {
      // Keep UI usable even if old/invalid cached forum payload exists.
    }
  }

  String _formatQuestionTime(DateTime value) {
    final DateTime now = DateTime.now();
    final Duration diff = now.difference(value);
    if (diff.inMinutes < 1) {
      return 'Just now';
    }
    if (diff.inHours < 1) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inDays < 1) {
      return '${diff.inHours}h ago';
    }
    return '${diff.inDays}d ago';
  }

  String _formatLiveDate(DateTime dateTime) {
    const List<String> weekdays = <String>[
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

    final int hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final String minute = dateTime.minute.toString().padLeft(2, '0');
    final String period = dateTime.hour >= 12 ? 'PM' : 'AM';
    final String weekday = weekdays[dateTime.weekday - 1];
    final String month = months[dateTime.month - 1];

    return '${hour.toString().padLeft(2, '0')}:$minute $period : $weekday, ${dateTime.day} $month ${dateTime.year}';
  }

  @override
  Widget build(BuildContext context) {
    final DateTime liveAt = _course.liveClassAt ?? DateTime(2025, 3, 11, 9, 44);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF2F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF2F5),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xFF8A8A8A),
            size: 40,
          ),
        ),
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            const SizedBox(
              width: 38,
              height: 38,
              child: Image(
                image: AssetImage('assets/logo.png'),
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'academy',
              style: TextStyle(
                color: Color(0xFF191B39),
                fontSize: 27,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE1E3E8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _course.title,
                        style: TextStyle(
                          fontSize: _sp(19, 24),
                          height: 1.18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 34),
                      onSelected: _handleMenuAction,
                      itemBuilder:
                          (BuildContext context) =>
                              const <PopupMenuEntry<String>>[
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
                const SizedBox(height: 16),
                Container(
                  height: 16,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9ECEF),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _progress,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF6D4BF5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      '${(_progress * 100).round()}% Complete',
                      style: TextStyle(
                        color: Color(0xFF757575),
                        fontSize: _sp(13, 16),
                      ),
                    ),
                    Text(
                      '$_completedCount/$_totalCount',
                      style: TextStyle(
                        color: Color(0xFF757575),
                        fontSize: _sp(13, 16),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _topTab(
                  label: 'Lessons',
                  icon: Icons.library_books_outlined,
                  active: _activeTab == _StudentCourseTab.lessons,
                  onTap:
                      () => setState(
                        () => _activeTab = _StudentCourseTab.lessons,
                      ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _topTab(
                  label: 'Live Class',
                  icon: Icons.add_box_outlined,
                  active: _activeTab == _StudentCourseTab.liveClass,
                  onTap:
                      () => setState(
                        () => _activeTab = _StudentCourseTab.liveClass,
                      ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _topTab(
                  label: 'Forum',
                  icon: Icons.forum_outlined,
                  active: _activeTab == _StudentCourseTab.forum,
                  onTap:
                      () =>
                          setState(() => _activeTab = _StudentCourseTab.forum),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_activeTab == _StudentCourseTab.lessons) _buildLessonsTab(),
          if (_activeTab == _StudentCourseTab.liveClass)
            _buildLiveClassTab(liveAt),
          if (_activeTab == _StudentCourseTab.forum) _buildForumTab(),
        ],
      ),
    );
  }

  Widget _topTab({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 74,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient:
              active
                  ? const LinearGradient(
                    colors: <Color>[Color(0xFF6A4EEB), Color(0xFF6E48F5)],
                  )
                  : null,
          color: active ? null : Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              color: active ? Colors.white : const Color(0xFF232323),
              size: 38 / 2,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? Colors.white : const Color(0xFF232323),
                  fontSize: _sp(16, 19),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonsTab() {
    final List<Lesson> lessons = _displayLessons;
    final Lesson firstLesson = lessons.first;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1E3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Introduction',
                  style: TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 19,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_up,
                size: 34,
                color: Colors.grey.shade800,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4EDFF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '00:04:33',
                  style: TextStyle(
                    color: const Color(0xFF2D65BF),
                    fontSize: _sp(13, 16),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E3D0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${lessons.length} Lessons',
                  style: TextStyle(
                    color: Color(0xFF8B6E56),
                    fontSize: _sp(13, 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          InkWell(
            onTap: () => _toggleLesson(firstLesson),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  _lessonCheckbox(
                    widget.controller.isLessonCompleted(firstLesson.id),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          firstLesson.title,
                          style: TextStyle(
                            fontSize: _sp(17, 21),
                            color: Color(0xFF2C3445),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${firstLesson.durationMinutes} Min',
                          style: TextStyle(
                            fontSize: _sp(13, 16),
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lessonCheckbox(bool isChecked) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: isChecked ? const Color(0xFF6D4BF5) : Colors.white,
        border: Border.all(
          color: isChecked ? const Color(0xFF6D4BF5) : const Color(0xFF1F1F1F),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child:
          isChecked
              ? const Icon(Icons.check, color: Colors.white, size: 22)
              : null,
    );
  }

  Widget _buildLiveClassTab(DateTime liveAt) {
    return Column(
      children: <Widget>[
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.event_available_outlined,
              color: Colors.grey.shade600,
              size: 42 / 2,
            ),
            const SizedBox(width: 8),
            const Text(
              'Zoom live class schedule',
              style: TextStyle(
                fontSize: 18,
                color: Color(0xFF2F3A4C),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _formatLiveDate(liveAt),
          style: TextStyle(
            fontSize: _sp(18, 24),
            color: Color(0xFF2F3A4C),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 72,
          width: double.infinity,
          color: const Color(0xFFD0EAF2),
        ),
        const SizedBox(height: 34),
        ElevatedButton.icon(
          onPressed: _openZoom,
          icon: const Icon(Icons.videocam, color: Color(0xFF1F2B3D), size: 26),
          label: Text(
            'Join live zoom class',
            style: TextStyle(
              fontSize: _sp(16, 20),
              fontWeight: FontWeight.w500,
            ),
          ),
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFF6D4BF5),
            elevation: 4,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForumTab() {
    final List<_ForumQuestion> questions = _filteredQuestions;

    return Column(
      children: <Widget>[
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            Expanded(
              child: Container(
                height: 84 / 2,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD3D6DC)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _forumSearchController,
                        onChanged: (String value) {
                          setState(() {
                            _forumQuery = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search questions...',
                          hintStyle: TextStyle(
                            color: Color(0xFFA3A3A3),
                            fontSize: 22 / 2,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 84 / 2,
              width: 84,
              child: ElevatedButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6D4BF5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: const Icon(Icons.search, size: 38 / 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              '${_courseQuestions.length} Questions in this course. ',
              style: const TextStyle(
                fontSize: 20 / 2,
                color: Color(0xFF1E1E1E),
              ),
            ),
            InkWell(
              onTap: _showAskQuestionDialog,
              child: const Text(
                'Ask a new question',
                style: TextStyle(fontSize: 20 / 2, color: Color(0xFF6D4BF5)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Divider(color: Color(0xFFD0D4DB), thickness: 1),
        const SizedBox(height: 6),
        if (questions.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'No matching questions.',
              style: TextStyle(color: Color(0xFF9AA0AB), fontSize: 14),
            ),
          ),
        ...questions.map(
          (_ForumQuestion item) => Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDCE0E8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1F2937),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.body,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF4B5563),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Text(
                      item.authorName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatQuestionTime(item.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum _StudentCourseTab { lessons, liveClass, forum }

class _ForumQuestion {
  const _ForumQuestion({
    required this.id,
    required this.title,
    required this.body,
    required this.authorName,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String authorName;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'body': body,
      'authorName': authorName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory _ForumQuestion.fromJson(Map<String, dynamic> json) {
    return _ForumQuestion(
      id:
          (json['id'] as String?) ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: (json['title'] as String?) ?? 'Untitled question',
      body: (json['body'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? 'Student',
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
