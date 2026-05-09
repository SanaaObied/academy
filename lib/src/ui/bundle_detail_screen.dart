import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../state/academy_controller.dart';

String _formatPrice(String price) {
  final String value = price.trim();
  if (value.isEmpty || value.toLowerCase() == 'free') {
    return 'Free';
  }
  return value.startsWith(r'$') ? value : '\$$value';
}

class BundleDetailScreen extends StatefulWidget {
  const BundleDetailScreen({
    super.key,
    required this.controller,
    required this.bundle,
  });

  final AcademyController controller;
  final Bundle bundle;

  @override
  State<BundleDetailScreen> createState() => _BundleDetailScreenState();
}

class _BundleDetailScreenState extends State<BundleDetailScreen> {
  bool _isEnrolled = false;

  static const String _paymentUrl =
      'https://demo.creativeitem.com/academy/payment';

  Bundle get _bundle => widget.bundle;

  bool get _isFreeBundle => _bundle.price.trim().toLowerCase() == 'free';

  String get _ctaLabel {
    if (_isFreeBundle) {
      return _isEnrolled ? 'Purchased' : 'Get Enroll';
    }
    return 'Buy Now';
  }

  Color get _ctaColor {
    if (_isFreeBundle && _isEnrolled) {
      return const Color(0xFF2CCAA1);
    }
    return const Color(0xFF6D4BF5);
  }

  List<Course> get _includedCourses {
    final List<Course> allCourses = widget.controller.courses;
    if (allCourses.isEmpty) {
      return <Course>[];
    }
    return allCourses.take(4).toList(growable: false);
  }

  static const String _descriptionText =
      'Create a distinctive resume to stand out from the crowd. Finding the perfect, creative resume template can be hard. InDesign can help you create a custom layout that sets you apart from others.';

  Future<void> _handleCtaPressed() async {
    if (_isFreeBundle) {
      if (!_isEnrolled) {
        setState(() {
          _isEnrolled = true;
        });
      }
      return;
    }
    final Uri uri = Uri.parse(_paymentUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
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
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Hero(
              tag: 'bundle-${_bundle.id}',
              child: Image.network(
                _bundle.imageUrl,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Container(
                      height: 220,
                      color: const Color(0xFFE5E7EB),
                      child: const Icon(Icons.image, color: Color(0xFF7B7B7B)),
                    ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _bundle.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                _formatPrice(_bundle.price),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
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
          const SizedBox(height: 18),
          const Text(
            'Included Courses',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 258,
            child:
                _includedCourses.isEmpty
                    ? const Center(
                      child: Text(
                        'No included courses available yet.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    )
                    : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _includedCourses.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (BuildContext context, int index) {
                        return _IncludedBundleCourseCard(
                          course: _includedCourses[index],
                        );
                      },
                    ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Description',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            _descriptionText,
            style: const TextStyle(
              fontSize: 16,
              height: 1.45,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }
}

class _IncludedBundleCourseCard extends StatelessWidget {
  const _IncludedBundleCourseCard({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final String imageUrl =
        course.imageUrl ??
        'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=700&h=500&fit=crop';

    return Container(
      width: 210,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: SizedBox(
              height: 140,
              width: double.infinity,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Container(
                      color: const Color(0xFFE5E7EB),
                      child: const Icon(Icons.image, color: Color(0xFF7B7B7B)),
                    ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: <Widget>[
                    const CircleAvatar(
                      radius: 11,
                      backgroundImage: NetworkImage(
                        'https://images.unsplash.com/photo-1607746882042-944635dfe10e?w=200&h=200&fit=crop',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        course.instructor,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF8B8B8B),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: <Widget>[
                    ...List<Widget>.generate(
                      5,
                      (int i) => Icon(
                        i < course.rating.round()
                            ? Icons.star
                            : Icons.star_border,
                        color: const Color(0xFFF3C623),
                        size: 15,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _formatPrice(course.price ?? 'Free'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
