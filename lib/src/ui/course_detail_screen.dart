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

  static const String _paymentUrl =
      'https://demo.creativeitem.com/academy/payment';
  static const String _fallbackVideoUrl =
      'https://www.youtube.com/watch?v=ysz5S6PUM-U';

  Course get _course => widget.course;

  bool get _isWishlisted => widget.controller.isWishlisted(_course.id);

  bool get _isFreeCourse => _course.price?.trim().toLowerCase() == 'free';

  String get _ctaLabel {
    if (_isFreeCourse) {
      return widget.controller.isEnrolled(_course.id)
          ? 'Purchased'
          : 'Get Enroll';
    }
    return 'Buy Now';
  }

  String get _tabTitle {
    switch (_activeTab) {
      case 1:
        return 'What you will learn';
      case 2:
        return 'What is Required';
      case 0:
      default:
        return 'What is Included';
    }
  }

  List<String> get _tabItems {
    switch (_activeTab) {
      case 1:
        return <String>[
          'Have the skills to start making money on the side, as a casual freelancer, or full time as a work-from-home freelancer',
          'Easily create a beautiful HTML & CSS website with Bootstrap (that does not look like generic Bootstrap websites!)',
          'Convert any static HTML & CSS website into a Custom WordPress theme',
        ];
      case 2:
        return <String>[
          'Basic understanding of computers and web browsers',
          'A desire to learn WordPress theme development',
          'A text editor and a modern web browser',
        ];
      case 0:
      default:
        return <String>[
          '24:11:44 Hours On demand videos',
          '${_course.lessons.length} Lessons',
          'High quality videos',
          'Life time access',
        ];
    }
  }

  Color get _ctaColor {
    if (_isFreeCourse && widget.controller.isEnrolled(_course.id)) {
      return const Color(0xFF2CCAA1);
    }
    return const Color(0xFF6D4BF5);
  }

  Future<void> _handleCtaPressed() async {
    if (_isFreeCourse) {
      if (!widget.controller.isEnrolled(_course.id)) {
        widget.controller.enrollCourse(_course.id);
      }
      return;
    }

    final Uri uri = Uri.parse(_paymentUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _handlePlayPressed() async {
    final String? lessonVideoUrl =
        _course.lessons.isNotEmpty
            ? _course.lessons.first.videoUrl.trim()
            : null;
    final String targetUrl =
        lessonVideoUrl != null && lessonVideoUrl.isNotEmpty
            ? lessonVideoUrl
            : _course.liveClassUrl ?? _fallbackVideoUrl;

    final Uri uri = Uri.parse(targetUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _handleWishlistPressed() async {
    final bool? shouldToggle = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Notifying'),
          content:
              _isWishlisted
                  ? const Text('Do you want to remove it?')
                  : const Text('Do you want to add it?'),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'No',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Yes',
                style: TextStyle(color: Color(0xFF4CAF50)),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldToggle != true) {
      return;
    }

    widget.controller.toggleWishlist(_course.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F6FA),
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
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        children: <Widget>[
          // Hero image with play overlay and floating favorite button
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: 260,
                  width: double.infinity,
                  child: Image.network(
                    _course.imageUrl ??
                        'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=1200&h=700&fit=crop',
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Container(
                          color: const Color(0xFFE5E7EB),
                          child: const Icon(
                            Icons.image,
                            color: Color(0xFF7B7B7B),
                          ),
                        ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: InkWell(
                    onTap: _handlePlayPressed,
                    borderRadius: BorderRadius.circular(31),
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(230),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        size: 36,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 16,
                bottom: -24,
                child: InkWell(
                  onTap: _handleWishlistPressed,
                  borderRadius: BorderRadius.circular(31),
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B6BFF),
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withAlpha(31),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isWishlisted ? Icons.favorite : Icons.favorite_border,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _course.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: const Color(0xFF4676D7),
                      child: Text(
                        _course.instructor.isEmpty
                            ? 'I'
                            : _course.instructor.characters.first.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _course.instructor,
                      style: const TextStyle(color: Color(0xFF7D7D7D)),
                    ),
                    const SizedBox(width: 12),
                    const Spacer(),
                    Row(
                      children: <Widget>[
                        ...List<Widget>.generate(
                          5,
                          (int i) => Icon(
                            i < _course.rating.round()
                                ? Icons.star
                                : Icons.star_border,
                            color: const Color(0xFFF3C623),
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${_course.rating.toStringAsFixed(1)})',
                          style: const TextStyle(
                            color: Color(0xFF7D7D7D),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Text(
                      _course.price ?? 'Free',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () async {
                        final Uri uri = Uri.parse(
                          _course.liveClassUrl ??
                              'https://example.com/course/${_course.id}',
                        );
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      icon: const Icon(
                        Icons.share_outlined,
                        color: Color(0xFF6B6B6B),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 4),
                    ElevatedButton(
                      onPressed: _handleCtaPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _ctaColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        _ctaLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _tabButton(
                  label: 'Includes',
                  icon: Icons.book_outlined,
                  active: _activeTab == 0,
                  onTap: () => setState(() => _activeTab = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tabButton(
                  label: 'Outcomes',
                  icon: Icons.trending_up,
                  active: _activeTab == 1,
                  onTap: () => setState(() => _activeTab = 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tabButton(
                  label: 'Requirements',
                  icon: Icons.fact_check_outlined,
                  active: _activeTab == 2,
                  onTap: () => setState(() => _activeTab = 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoCard(),
          const SizedBox(height: 12),
          Text(
            'Course Curriculum',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 10),
          _buildCurriculumPreview(),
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
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient:
              active
                  ? const LinearGradient(
                    colors: <Color>[Color(0xFF7A57FF), Color(0xFF6A4EEB)],
                  )
                  : null,
          color: active ? null : const Color(0xFFF7F8FB),
          boxShadow:
              active
                  ? <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                  : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 16,
              color: active ? Colors.white : const Color(0xFF2A2A2A),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : const Color(0xFF2A2A2A),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _tabTitle,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w500,
              color: Color(0xFF7A7A7A),
            ),
          ),
          const SizedBox(height: 26),
          for (int index = 0; index < _tabItems.length; index++) ...<Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _tabItems[index],
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF5B5B5B),
                  height: 1.5,
                ),
              ),
            ),
            if (index != _tabItems.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE6E6E6),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildCurriculumPreview() {
    final List<CourseSection> sections = <CourseSection>[
      CourseSection(
        id: 'getting-started',
        title: 'Getting Started With This Course',
        durationLabel: '18:50:32',
        lessons: _course.lessons,
      ),
      CourseSection(
        id: 'iframe',
        title: 'Iframe Section',
        durationLabel: '05:10:22',
        lessons: _course.lessons,
      ),
    ];

    return Column(
      children: sections
          .map((CourseSection section) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(9, 10, 9, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8E8E8), width: 0.8),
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
                            fontSize: 15,
                            color: Color(0xFF5A5A5A),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.grey.shade600,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4EDFF),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          section.durationLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF5C7FD8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E3D0),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          '${section.lessons.length} Lessons',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF9E7A5E),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          })
          .toList(growable: false),
    );
  }
}
