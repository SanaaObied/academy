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
                onPressed: () {},
                icon: const Icon(
                  Icons.search,
                  color: Color(0xFF6B6B6B),
                  size: 28,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionHeader(
          title: 'Top Course',
          actionLabel: 'All courses',
          onTap: () {},
        ),
        SizedBox(
          height: 275,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: topCourses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int index) {
              final Course course = topCourses[index];
              return _CourseCard(course: course, controller: controller);
            },
          ),
        ),
        const SizedBox(height: 14),
        _SectionHeader(
          title: 'Bundles',
          actionLabel: 'All bundles',
          onTap: () {},
        ),
        SizedBox(
          height: 204,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: topBundles.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int index) {
              return _BundleCard(bundle: topBundles[index]);
            },
          ),
        ),
        const SizedBox(height: 14),
        _SectionHeader(
          title: 'Course Categories',
          actionLabel: 'All courses',
          onTap: () {},
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (BuildContext context, int index) {
            return _CategoryRow(category: categories[index]);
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
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontSize: 36,
              height: 0.9,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F1F1F),
            ),
          ),
          InkWell(
            onTap: onTap,
            child: Row(
              children: <Widget>[
                Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 24,
                    height: 0.9,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4D4D4D),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF8B6BFF),
                  size: 30,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.controller});

  final Course course;
  final AcademyController controller;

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
        width: 236,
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
                height: 126,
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
            const SizedBox(height: 10),
            Text(
              course.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 10,
                  backgroundColor: const Color(0xFF4676D7),
                  child: Text(
                    course.instructor.isEmpty
                        ? 'I'
                        : course.instructor.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    course.instructor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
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
                    size: 17,
                  ),
                ),
                const Spacer(),
                Text(
                  course.price ?? 'Free',
                  style: const TextStyle(
                    fontSize: 17,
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
  const _BundleCard({required this.bundle});

  final Bundle bundle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 236,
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
              height: 90,
              width: double.infinity,
              child: Image.network(
                bundle.imageUrl,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Container(
                      color: const Color(0xFFE5E7EB),
                      child: const Icon(Icons.image, color: Color(0xFF7B7B7B)),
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

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});

  final _CategoryItemData category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 104,
              height: 62,
              child: Image.network(
                category.imageUrl,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Container(
                      color: const Color(0xFFE5E7EB),
                      child: const Icon(Icons.image, color: Color(0xFF7B7B7B)),
                    ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  category.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7D7D7D),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 64,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFFF1F2F5),
            ),
            child: const Icon(Icons.arrow_forward, color: Color(0xFF8B6BFF)),
          ),
        ],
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
