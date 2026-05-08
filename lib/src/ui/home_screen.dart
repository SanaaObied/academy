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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? child) {
        final List<Widget> pages = <Widget>[
          _HomeTab(controller: widget.controller),
          _MyCoursesTab(controller: widget.controller),
          _WishlistTab(controller: widget.controller),
          _AccountTab(controller: widget.controller),
        ];

        return Scaffold(
          backgroundColor: const Color(0xFFEFF2F5),
          body: SafeArea(child: pages[_currentIndex]),
          floatingActionButton:
              _currentIndex == 0 || _currentIndex == 1
                  ? FloatingActionButton(
                    onPressed: () {},
                    backgroundColor: const Color(0xFF364A63),
                    child: const Icon(Icons.tune, color: Colors.white),
                  )
                  : null,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: Colors.black,
            unselectedItemColor: const Color(0xFF8E8E93),
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Icons.home_filled),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.school_outlined),
                label: 'My Course',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border),
                label: 'Wishlist',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_circle_outlined),
                label: 'Account',
              ),
            ],
            onTap: (int index) {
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

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.controller});

  final AcademyController controller;

  @override
  Widget build(BuildContext context) {
    final double viewportWidth = MediaQuery.sizeOf(context).width;
    final double courseCardWidth = (viewportWidth * 0.58).clamp(180.0, 280.0);
    final double bundleCardWidth = (viewportWidth * 0.68).clamp(210.0, 320.0);
    final double courseImageHeight = courseCardWidth * 0.63;
    final double bundleImageHeight = bundleCardWidth * 0.38;
    final double topCourseSectionHeight = courseCardWidth * 1.35;
    final double bundlesSectionHeight = bundleCardWidth * 0.86;

    final List<Course> topCourses = controller.courses
        .take(4)
        .toList(growable: false);
    final List<Bundle> topBundles = controller.bundles
        .take(4)
        .toList(growable: false);
    final List<_CategoryItemData> categories = const <_CategoryItemData>[
      _CategoryItemData(
        title: 'Web Design',
        subtitle: '4 Sub-Categories',
        imageUrl:
            'https://images.unsplash.com/photo-1517180102446-f3ece451e9d8?w=700&h=500&fit=crop',
      ),
      _CategoryItemData(
        title: 'Graphic Design',
        subtitle: '5 Sub-Categories',
        imageUrl:
            'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?w=700&h=500&fit=crop',
      ),
      _CategoryItemData(
        title: 'User Experience',
        subtitle: '6 Sub-Categories',
        imageUrl:
            'https://images.unsplash.com/photo-1507238691740-187a5b1d37b8?w=700&h=500&fit=crop',
      ),
      _CategoryItemData(
        title: 'Interior Design',
        subtitle: '5 Sub-Categories',
        imageUrl:
            'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=700&h=500&fit=crop',
      ),
      _CategoryItemData(
        title: '3D and Animation',
        subtitle: '6 Sub-Categories',
        imageUrl:
            'https://images.unsplash.com/photo-1481026469463-66327c86e544?w=700&h=500&fit=crop',
      ),
    ];

    return ListView(
      children: <Widget>[
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Image(
                      image: AssetImage('assets/logo.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'academy',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF222222),
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder:
                          (BuildContext context) =>
                              _HomeCourseSearchInputScreen(
                                controller: controller,
                              ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.search,
                  color: Color(0xFF6B6B6B),
                  size: 28,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionHeader(
          title: 'Top Course',
          actionLabel: 'All courses',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder:
                    (BuildContext context) => _HomeCourseSearchResultsScreen(
                      controller: controller,
                      query: '',
                    ),
              ),
            );
          },
        ),
        SizedBox(
          height: topCourseSectionHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: topCourses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (BuildContext context, int index) {
              final Course course = topCourses[index];
              return _CourseCard(
                course: course,
                controller: controller,
                cardWidth: courseCardWidth,
                imageHeight: courseImageHeight,
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        _SectionHeader(
          title: 'Bundles',
          actionLabel: 'All bundles',
          onTap: () => debugPrint('All bundles tapped'),
        ),
        SizedBox(
          height: bundlesSectionHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: topBundles.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (BuildContext context, int index) {
              return _BundleCard(
                bundle: topBundles[index],
                cardWidth: bundleCardWidth,
                imageHeight: bundleImageHeight,
                onTap:
                    () =>
                        debugPrint('Opened bundle: ${topBundles[index].title}'),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        _SectionHeader(
          title: 'Course Categories',
          actionLabel: 'All courses',
          onTap: () {
            // Print all category images
            debugPrint('All courses in categories:');
            for (final _CategoryItemData cat in categories) {
              debugPrint('  Category: ${cat.title} - Image: ${cat.imageUrl}');
            }
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder:
                    (BuildContext context) => _HomeCourseSearchResultsScreen(
                      controller: controller,
                      query: '',
                    ),
              ),
            );
          },
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (BuildContext context, int index) {
            return _CategoryRowCard(category: categories[index]);
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onTap,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool compact = constraints.maxWidth < 430;
          final double titleSize = compact ? 34 : 42;
          final double actionSize = compact ? 14 : 18;
          final double iconSize = compact ? 24 : 28;

          return Row(
            children: <Widget>[
              Expanded(
                flex: 6,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: titleSize,
                    height: 0.95,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F1F1F),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: onTap,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            actionLabel,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: actionSize,
                              height: 1.0,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF4D4D4D),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: const Color(0xFF8B6BFF),
                            size: iconSize,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.controller,
    required this.cardWidth,
    required this.imageHeight,
  });

  final Course course;
  final AcademyController controller;
  final double cardWidth;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder:
                (BuildContext context) =>
                    CourseDetailScreen(controller: controller, course: course),
          ),
        );
      },
      child: Container(
        width: cardWidth,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0F0F0)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: Image.network(
                  course.imageUrl ??
                      'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=700&h=500&fit=crop',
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
            const SizedBox(height: 11),
            Text(
              course.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                height: 1.24,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 9),
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 9,
                  backgroundColor: const Color(0xFF4676D7),
                  child: Text(
                    course.instructor.isEmpty
                        ? 'I'
                        : course.instructor.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    course.instructor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF767676),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                ...List<Widget>.generate(
                  5,
                  (int i) => Icon(
                    i < course.rating.round() ? Icons.star : Icons.star_border,
                    color: const Color(0xFFF3C623),
                    size: 16,
                  ),
                ),
                const Spacer(),
                Text(
                  course.price ?? 'Free',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BundleCard extends StatelessWidget {
  const _BundleCard({
    required this.bundle,
    required this.cardWidth,
    required this.imageHeight,
    required this.onTap,
  });

  final Bundle bundle;
  final double cardWidth;
  final double imageHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: cardWidth,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: Image.network(
                  bundle.imageUrl,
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
            const SizedBox(height: 8),
            Text(
              bundle.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const Spacer(),
            Row(
              children: <Widget>[
                ...List<Widget>.generate(
                  5,
                  (int i) => const Icon(
                    Icons.star_border,
                    color: Color(0xFFF3C623),
                    size: 16,
                  ),
                ),
                const Spacer(),
                Text(
                  bundle.price,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryItemData {
  const _CategoryItemData({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
}

class _CategoryRowCard extends StatelessWidget {
  const _CategoryRowCard({required this.category});

  final _CategoryItemData category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        debugPrint('Selected category: ${category.title}');
        debugPrint('  Image URL: ${category.imageUrl}');
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 112,
                height: 72,
                child: Image.network(
                  category.imageUrl,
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
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    category.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F1F1F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category.subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF7D7D7D),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 64,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F2F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_forward,
                color: Color(0xFF8B6BFF),
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeCourseSearchInputScreen extends StatefulWidget {
  const _HomeCourseSearchInputScreen({required this.controller});

  final AcademyController controller;

  @override
  State<_HomeCourseSearchInputScreen> createState() =>
      _HomeCourseSearchInputScreenState();
}

class _HomeCourseSearchInputScreenState
    extends State<_HomeCourseSearchInputScreen> {
  late final TextEditingController _queryController;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _openResults() {
    final String query = _queryController.text.trim();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder:
            (BuildContext context) => _HomeCourseSearchResultsScreen(
              controller: widget.controller,
              query: query,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF2F5),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              height: 58,
              color: const Color(0xFFE9EDF0),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.search, color: Color(0xFF979797), size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _openResults(),
                      decoration: const InputDecoration(
                        hintText: 'Search Here',
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                          color: Color(0xFF2A2A2A),
                          fontSize: 33 / 2,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF111111),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(
                      Icons.cancel_outlined,
                      color: Color(0xFF8C8C8C),
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Type In Search Bar...',
                  style: TextStyle(fontSize: 34 / 2, color: Color(0xFF808080)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeCourseSearchResultsScreen extends StatelessWidget {
  const _HomeCourseSearchResultsScreen({
    required this.controller,
    required this.query,
  });

  final AcademyController controller;
  final String query;

  @override
  Widget build(BuildContext context) {
    final String normalized = query.trim().toLowerCase();
    final List<Course> matchedCourses =
        normalized.isEmpty
            ? controller.courses
            : controller.courses
                .where((Course course) {
                  return course.title.toLowerCase().contains(normalized) ||
                      course.instructor.toLowerCase().contains(normalized) ||
                      course.category.toLowerCase().contains(normalized);
                })
                .toList(growable: false);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF2F5),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.arrow_back, size: 28),
                  ),
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: Image(
                      image: AssetImage('assets/logo.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'academy',
                    style: TextStyle(
                      fontSize: 43 / 2,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF14162C),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
              child: Text(
                'Showing ${matchedCourses.length} Courses',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111111),
                ),
              ),
            ),
            Expanded(
              child:
                  matchedCourses.isEmpty
                      ? Center(
                        child: Text(
                          'No courses found for "$query"',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF6E6E6E),
                          ),
                        ),
                      )
                      : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                        itemCount: matchedCourses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (BuildContext context, int index) {
                          return _SearchResultCourseCard(
                            course: matchedCourses[index],
                            controller: controller,
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCourseCard extends StatelessWidget {
  const _SearchResultCourseCard({
    required this.course,
    required this.controller,
  });

  final Course course;
  final AcademyController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder:
                  (BuildContext context) => CourseDetailScreen(
                    controller: controller,
                    course: course,
                  ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 112,
                  height: 84,
                  child: Image.network(
                    course.imageUrl ??
                        'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=700&h=500&fit=crop',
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1D2230),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      course.instructor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF8B8B8B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        ...List<Widget>.generate(
                          5,
                          (int i) => Icon(
                            i < course.rating.round()
                                ? Icons.star
                                : Icons.star_border,
                            color: const Color(0xFFF3C623),
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${course.rating.toStringAsFixed(1)})',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF727272),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${course.lessons.length})',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF727272),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                course.price ?? 'Free',
                style: const TextStyle(
                  fontSize: 34 / 2,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A2130),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyCoursesTab extends StatefulWidget {
  const _MyCoursesTab({required this.controller});

  final AcademyController controller;

  @override
  State<_MyCoursesTab> createState() => _MyCoursesTabState();
}

class _MyCoursesTabState extends State<_MyCoursesTab> {
  bool _showBundles = false;

  @override
  Widget build(BuildContext context) {
    final List<Course> enrolled = widget.controller.courses
        .where((Course c) => widget.controller.isEnrolled(c.id))
        .toList(growable: false);
    final List<Bundle> bundles = widget.controller.bundles;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _switchButton(
                label: 'My Courses',
                icon: Icons.menu_book_rounded,
                selected: !_showBundles,
                onTap: () => setState(() => _showBundles = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _switchButton(
                label: 'My Bundles',
                icon: Icons.inventory_2_outlined,
                selected: _showBundles,
                onTap: () => setState(() => _showBundles = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (!_showBundles && enrolled.isEmpty)
          const Center(child: Text('No courses enrolled yet.')),
        if (_showBundles && bundles.isEmpty)
          const Center(child: Text('No bundles available yet.')),
        if (!_showBundles)
          ...enrolled.map((Course course) {
            final double progress = widget.controller.progressFor(course);
            final int completed = widget.controller.completedLessonsFor(course);
            final int total = course.lessons.length;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder:
                          (BuildContext context) => CourseDetailScreen(
                            controller: widget.controller,
                            course: course,
                          ),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: SizedBox(
                        height: 130,
                        width: double.infinity,
                        child: Image.network(
                          course.imageUrl ?? '',
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => Container(
                                color: const Color(0xFFE5E7EB),
                                child: const Icon(Icons.image),
                              ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            course.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              ...List<Widget>.generate(
                                5,
                                (int i) => Icon(
                                  i < course.rating.round()
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: const Color(0xFFF3C623),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text('(${course.rating.toStringAsFixed(1)})'),
                            ],
                          ),
                          const SizedBox(height: 8),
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
                              Text('${(progress * 100).round()}% Completed'),
                              Text('$completed/$total'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        if (_showBundles)
          ...bundles.map((Bundle bundle) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: SizedBox(
                      height: 130,
                      width: double.infinity,
                      child: Image.network(
                        bundle.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => Container(
                              color: const Color(0xFFE5E7EB),
                              child: const Icon(Icons.image),
                            ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            bundle.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          bundle.price,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _switchButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient:
              selected
                  ? const LinearGradient(
                    colors: <Color>[Color(0xFF6A4EEB), Color(0xFF6E48F5)],
                  )
                  : null,
          color: selected ? null : const Color(0xFFEFF2F5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : const Color(0xFF333333),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistTab extends StatelessWidget {
  const _WishlistTab({required this.controller});

  final AcademyController controller;

  @override
  Widget build(BuildContext context) {
    final List<Course> wishlist = controller.courses
        .where((Course c) => controller.isWishlisted(c.id))
        .toList(growable: false);

    if (wishlist.isEmpty) {
      return const Center(child: Text('No courses in wishlist yet.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: wishlist.length,
      itemBuilder: (BuildContext context, int index) {
        final Course course = wishlist[index];
        return Card(
          child: ListTile(
            title: Text(course.title),
            subtitle: Text(course.instructor),
            trailing: IconButton(
              onPressed: () => controller.toggleWishlist(course.id),
              icon: const Icon(Icons.favorite, color: Colors.red),
            ),
          ),
        );
      },
    );
  }
}

class _AccountTab extends StatelessWidget {
  const _AccountTab({required this.controller});

  final AcademyController controller;

  @override
  Widget build(BuildContext context) {
    final UserProfile? user = controller.user;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        Container(
          color: const Color(0xFFDDE2E7),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 26),
          child: Column(
            children: <Widget>[
              const CircleAvatar(
                radius: 58,
                backgroundImage: NetworkImage(
                  'https://images.unsplash.com/photo-1607746882042-944635dfe10e?w=300&h=300&fit=crop',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2C3642),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _AccountActionTile(
          icon: Icons.account_circle_outlined,
          title: 'Edit Profile',
          onTap: () {},
        ),
        _AccountActionTile(
          icon: Icons.key,
          title: 'Change Password',
          onTap: () {},
        ),
        _AccountActionTile(
          icon: Icons.person_remove_alt_1_outlined,
          title: 'Delete Your Account',
          onTap: () {},
        ),
        _AccountActionTile(
          icon: Icons.logout,
          title: 'Log Out',
          onTap: controller.logout,
        ),
      ],
    );
  }
}

class _AccountActionTile extends StatelessWidget {
  const _AccountActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF9B80FF),
                  ),
                  child: Icon(icon, color: Colors.white, size: 23),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C3642),
                    ),
                  ),
                ),
                Container(
                  width: 48,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F2F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: Color(0xFF8B6BFF),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
