import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/academy_controller.dart';
import 'course_detail_screen.dart';
import 'student_course_open_screen.dart';
import 'student_edit_profile_screen.dart';
import 'student_change_password_screen.dart';
import 'student_delete_account_screen.dart';
import 'bundle_detail_screen.dart';

String _formatPrice(String? price) {
  final String value = (price ?? 'Free').trim();
  if (value.isEmpty || value.toLowerCase() == 'free') {
    return 'Free';
  }
  return value.startsWith(r'$') ? value : '\$$value';
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AcademyController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  _CourseFilterSelection _activeFilter = const _CourseFilterSelection();

  List<Course> _baseCoursesForTab(int tabIndex) {
    if (tabIndex == 1) {
      return widget.controller.courses
          .where((Course c) => widget.controller.isEnrolled(c.id))
          .toList(growable: false);
    }
    if (tabIndex == 2) {
      return widget.controller.courses
          .where((Course c) => widget.controller.isWishlisted(c.id))
          .toList(growable: false);
    }
    return widget.controller.courses;
  }

  String _tabLabel(int tabIndex) {
    if (tabIndex == 1) {
      return 'My Course';
    }
    if (tabIndex == 2) {
      return 'Wishlist';
    }
    return 'Home';
  }

  String _courseLevel(Course course) {
    final String description = course.description.toLowerCase();
    if (description.contains('advanced')) {
      return 'Advanced';
    }
    if (description.contains('intermediate')) {
      return 'Intermediate';
    }
    if (description.contains('beginner')) {
      return 'Beginner';
    }

    if (course.lessons.length >= 6) {
      return 'Advanced';
    }
    if (course.lessons.length >= 4) {
      return 'Intermediate';
    }
    return 'Beginner';
  }

  String _courseLanguage(Course course) {
    final String description = course.description;
    final List<String> knownLanguages = <String>[
      'Arabic',
      'Bangla',
      'Bulgarian',
      'English',
      'Franais',
      'Norwegian',
      'Portugues',
      'Romanian',
      'Russian',
      'Spanish',
      'Taglish',
      'Trke',
      'Vietnamese',
    ];

    for (final String language in knownLanguages) {
      if (description.toLowerCase().contains(language.toLowerCase())) {
        return language;
      }
    }
    return 'English';
  }

  bool _matchesRating(Course course, String ratingFilter) {
    if (ratingFilter == 'All Rating') {
      return true;
    }
    if (ratingFilter == '1 Star & Up') {
      return course.rating >= 1;
    }
    if (ratingFilter == '2 Stars & Up') {
      return course.rating >= 2;
    }
    if (ratingFilter == '3 Stars & Up') {
      return course.rating >= 3;
    }
    if (ratingFilter == '4 Stars & Up') {
      return course.rating >= 4;
    }
    if (ratingFilter == '5 Stars') {
      return course.rating >= 5;
    }
    return true;
  }

  List<Course> _applyFilter(
    List<Course> courses,
    _CourseFilterSelection filter,
  ) {
    return courses
        .where((Course course) {
          if (filter.category != 'All Category' &&
              course.category != filter.category) {
            return false;
          }
          if (filter.subcategory != 'All Sub-Category' &&
              course.subcategory != filter.subcategory) {
            return false;
          }

          final bool isFree =
              course.price == null ||
              course.price!.trim().isEmpty ||
              course.price!.trim().toLowerCase() == 'free';
          if (filter.pricing == 'Free' && !isFree) {
            return false;
          }
          if (filter.pricing == 'Paid' && isFree) {
            return false;
          }

          if (filter.level != 'All Level' &&
              _courseLevel(course) != filter.level) {
            return false;
          }
          if (filter.language != 'All Language' &&
              _courseLanguage(course) != filter.language) {
            return false;
          }
          if (!_matchesRating(course, filter.rating)) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  Future<void> _openFilterSheet() async {
    debugPrint('Open filter from tab: ${_tabLabel(_currentIndex)}');
    final List<Course> baseCourses = _baseCoursesForTab(_currentIndex);
    final _CourseFilterSelection? selected =
        await showModalBottomSheet<_CourseFilterSelection>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (BuildContext context) {
            return _CourseFilterSheet(
              initialFilter: _activeFilter,
              courses: baseCourses,
            );
          },
        );

    if (!mounted || selected == null) {
      return;
    }

    final List<Course> filteredCourses = _applyFilter(baseCourses, selected);
    debugPrint(
      'Applied filter: category=${selected.category}, subcategory=${selected.subcategory}, pricing=${selected.pricing}, level=${selected.level}, language=${selected.language}, rating=${selected.rating}',
    );
    debugPrint('Filtered courses count: ${filteredCourses.length}');
    for (final Course course in filteredCourses) {
      debugPrint('Filtered image: ${course.imageUrl ?? ''}');
    }

    setState(() {
      _activeFilter = selected;
    });

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (BuildContext context) => _FilteredCoursesScreen(
              controller: widget.controller,
              title: _tabLabel(_currentIndex),
              courses: filteredCourses,
            ),
      ),
    );
  }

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
              _currentIndex <= 2
                  ? FloatingActionButton(
                    onPressed: _openFilterSheet,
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

class _CourseFilterSelection {
  const _CourseFilterSelection({
    this.category = 'All Category',
    this.subcategory = 'All Sub-Category',
    this.pricing = 'All Price',
    this.level = 'All Level',
    this.language = 'All Language',
    this.rating = 'All Rating',
  });

  final String category;
  final String subcategory;
  final String pricing;
  final String level;
  final String language;
  final String rating;

  _CourseFilterSelection copyWith({
    String? category,
    String? subcategory,
    String? pricing,
    String? level,
    String? language,
    String? rating,
  }) {
    return _CourseFilterSelection(
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      pricing: pricing ?? this.pricing,
      level: level ?? this.level,
      language: language ?? this.language,
      rating: rating ?? this.rating,
    );
  }
}

class _CourseFilterSheet extends StatefulWidget {
  const _CourseFilterSheet({
    required this.initialFilter,
    required this.courses,
  });

  final _CourseFilterSelection initialFilter;
  final List<Course> courses;

  @override
  State<_CourseFilterSheet> createState() => _CourseFilterSheetState();
}

class _CourseFilterSheetState extends State<_CourseFilterSheet> {
  late _CourseFilterSelection _selected;

  static const List<String> _pricingOptions = <String>[
    'All Price',
    'Free',
    'Paid',
  ];
  static const List<String> _levelOptions = <String>[
    'All Level',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];
  static const List<String> _languageOptions = <String>[
    'All Language',
    'Arabic',
    'Bangla',
    'Bulgarian',
    'English',
    'Franais',
    'Norwegian',
    'Portugues',
    'Romanian',
    'Russian',
    'Spanish',
    'Taglish',
    'Trke',
    'Vietnamese',
  ];
  static const List<String> _ratingOptions = <String>[
    'All Rating',
    '1 Star & Up',
    '2 Stars & Up',
    '3 Stars & Up',
    '4 Stars & Up',
    '5 Stars',
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialFilter;
  }

  List<String> _categoryOptions() {
    final Set<String> unique =
        widget.courses
            .map((Course c) => c.category)
            .where((String category) => category.trim().isNotEmpty)
            .toSet();
    final List<String> categories = unique.toList()..sort();
    return <String>['All Category', ...categories];
  }

  List<String> _subcategoryOptions() {
    final Iterable<Course> source =
        _selected.category == 'All Category'
            ? widget.courses
            : widget.courses.where(
              (Course c) => c.category == _selected.category,
            );
    final Set<String> unique =
        source
            .map((Course c) => c.subcategory)
            .where((String subcategory) => subcategory.trim().isNotEmpty)
            .toSet();
    final List<String> subcategories = unique.toList()..sort();
    return <String>['All Sub-Category', ...subcategories];
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 31 / 2,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1D2433),
        ),
      ),
    );
  }

  Widget _dropdownField({
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: options.contains(value) ? value : options.first,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        filled: true,
        fillColor: const Color(0xFFF8F8F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E2E2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E2E2)),
        ),
      ),
      style: const TextStyle(
        fontSize: 28 / 2,
        fontWeight: FontWeight.w400,
        color: Color(0xFF3D3D3D),
      ),
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      items: options
          .map(
            (String item) =>
                DropdownMenuItem<String>(value: item, child: Text(item)),
          )
          .toList(growable: false),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> categories = _categoryOptions();
    final List<String> subcategories = _subcategoryOptions();

    return SafeArea(
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.88,
        decoration: const BoxDecoration(
          color: Color(0xFFEFF2F5),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Filter Courses',
                      style: TextStyle(
                        fontSize: 36 / 2,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1D2433),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.cancel_outlined,
                      color: Color(0xFF888888),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: <Widget>[
                    _fieldLabel('Category'),
                    _dropdownField(
                      value: _selected.category,
                      options: categories,
                      onChanged: (String? value) {
                        if (value == null) return;
                        setState(() {
                          _selected = _selected.copyWith(
                            category: value,
                            subcategory: 'All Sub-Category',
                          );
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel('Sub Category'),
                    _dropdownField(
                      value: _selected.subcategory,
                      options: subcategories,
                      onChanged: (String? value) {
                        if (value == null) return;
                        setState(() {
                          _selected = _selected.copyWith(subcategory: value);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel('Pricing'),
                    _dropdownField(
                      value: _selected.pricing,
                      options: _pricingOptions,
                      onChanged: (String? value) {
                        if (value == null) return;
                        setState(() {
                          _selected = _selected.copyWith(pricing: value);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel('Level'),
                    _dropdownField(
                      value: _selected.level,
                      options: _levelOptions,
                      onChanged: (String? value) {
                        if (value == null) return;
                        setState(() {
                          _selected = _selected.copyWith(level: value);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel('Language'),
                    _dropdownField(
                      value: _selected.language,
                      options: _languageOptions,
                      onChanged: (String? value) {
                        if (value == null) return;
                        setState(() {
                          _selected = _selected.copyWith(language: value);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel('Rating'),
                    _dropdownField(
                      value: _selected.rating,
                      options: _ratingOptions,
                      onChanged: (String? value) {
                        if (value == null) return;
                        setState(() {
                          _selected = _selected.copyWith(rating: value);
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _selected = const _CourseFilterSelection();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(46),
                              side: const BorderSide(color: Color(0xFFD8D8D8)),
                              backgroundColor: const Color(0xFFF8F8F8),
                              foregroundColor: const Color(0xFF1D1D1D),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                () => Navigator.of(context).pop(_selected),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(46),
                              backgroundColor: const Color(0xFF6C4CF0),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('Filter'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilteredCoursesScreen extends StatelessWidget {
  const _FilteredCoursesScreen({
    required this.controller,
    required this.title,
    required this.courses,
  });

  final AcademyController controller;
  final String title;
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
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
                    onPressed: () => Navigator.of(context).pop(),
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
                '$title - Showing ${courses.length} Courses',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111111),
                ),
              ),
            ),
            Expanded(
              child:
                  courses.isEmpty
                      ? const Center(
                        child: Text(
                          'No courses found for this filter.',
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF6E6E6E),
                          ),
                        ),
                      )
                      : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                        itemCount: courses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (BuildContext context, int index) {
                          return _SearchResultCourseCard(
                            course: courses[index],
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

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.controller});

  final AcademyController controller;

  @override
  Widget build(BuildContext context) {
    final double viewportWidth = MediaQuery.sizeOf(context).width;
    final double courseCardWidth = (viewportWidth * 0.42).clamp(110.0, 160.0);
    final double bundleCardWidth = (viewportWidth * 0.48).clamp(120.0, 180.0);
    final double courseImageHeight = courseCardWidth * 0.52;
    final double bundleImageHeight = bundleCardWidth * 0.48;
    final double topCourseSectionHeight = courseCardWidth * 1.12;
    final double bundlesSectionHeight = bundleCardWidth * 0.96;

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
          padding: const EdgeInsets.fromLTRB(10, 10, 8, 8),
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
        const SizedBox(height: 10),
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
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: topCourses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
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
        const SizedBox(height: 10),
        _SectionHeader(
          title: 'Bundles',
          actionLabel: 'All bundles',
          onTap: () {
            debugPrint('All bundles tapped');
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder:
                    (BuildContext context) =>
                        _AllBundlesScreen(controller: controller),
              ),
            );
          },
        ),
        SizedBox(
          height: bundlesSectionHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: topBundles.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int index) {
              return _BundleCard(
                bundle: topBundles[index],
                cardWidth: bundleCardWidth,
                imageHeight: bundleImageHeight,
                onTap: () async {
                  final String imageUrl = topBundles[index].imageUrl;
                  debugPrint('Selected bundle image UI/UX: $imageUrl');
                  await precacheImage(NetworkImage(imageUrl), context);
                  if (!context.mounted) {
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder:
                          (BuildContext context) => BundleDetailScreen(
                            controller: controller,
                            bundle: topBundles[index],
                          ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 10),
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
          padding: const EdgeInsets.symmetric(horizontal: 10),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (BuildContext context, int index) {
            return _CategoryRowCard(
              controller: controller,
              category: categories[index],
            );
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
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool compact = constraints.maxWidth < 430;
          final double titleSize = compact ? 24 : 28;
          final double actionSize = compact ? 11 : 13;
          final double iconSize = compact ? 18 : 20;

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
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        debugPrint('Opened course detail: ${course.title}');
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
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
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
              borderRadius: BorderRadius.circular(12),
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
            const SizedBox(height: 6),
            Text(
              course.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                height: 1.18,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 7,
                  backgroundColor: const Color(0xFF4676D7),
                  child: Text(
                    course.instructor.isEmpty
                        ? 'I'
                        : course.instructor.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    course.instructor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF767676),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: <Widget>[
                ...List<Widget>.generate(
                  5,
                  (int i) => Icon(
                    i < course.rating.round() ? Icons.star : Icons.star_border,
                    color: const Color(0xFFF3C623),
                    size: 11,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatPrice(course.price),
                  style: const TextStyle(
                    fontSize: 12,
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
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Hero(
                tag: 'bundle-${bundle.id}',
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
            ),
            const SizedBox(height: 6),
            Text(
              bundle.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                ...List<Widget>.generate(
                  5,
                  (int i) => const Icon(
                    Icons.star_border,
                    color: Color(0xFFF3C623),
                    size: 11,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatPrice(bundle.price),
                  style: const TextStyle(
                    fontSize: 11,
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
  const _CategoryRowCard({required this.controller, required this.category});

  final AcademyController controller;
  final _CategoryItemData category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder:
                (BuildContext context) => _CategoryDetailScreen(
                  controller: controller,
                  category: category,
                ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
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
                width: 80,
                height: 52,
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
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    category.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F1F1F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category.subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7D7D7D),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 48,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F2F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_forward,
                color: Color(0xFF8B6BFF),
                size: 20,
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

class _CategoryDetailScreen extends StatelessWidget {
  const _CategoryDetailScreen({
    required this.controller,
    required this.category,
  });

  final AcademyController controller;
  final _CategoryItemData category;

  @override
  Widget build(BuildContext context) {
    final String normalized = category.title.trim().toLowerCase();
    final List<Course> matchedCourses = controller.courses
        .where((Course course) {
          return course.category.toLowerCase().contains(normalized) ||
              course.title.toLowerCase().contains(normalized) ||
              course.instructor.toLowerCase().contains(normalized);
        })
        .toList(growable: false);

    // Get unique subcategories
    final List<String> subcategories =
        matchedCourses.map((Course c) => c.subcategory).toSet().toList()
          ..sort();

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
                    onPressed: () => Navigator.of(context).pop(),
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                children: <Widget>[
                  Text(
                    category.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Showing ${subcategories.length} Sub-Categories',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (subcategories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Center(
                        child: Text(
                          'No subcategories found',
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF6E6E6E),
                          ),
                        ),
                      ),
                    )
                  else
                    ...subcategories.asMap().entries.map((
                      MapEntry<int, String> entry,
                    ) {
                      final int index = entry.key + 1;
                      final String subcategory = entry.value;
                      final int courseCount =
                          matchedCourses
                              .where((Course c) => c.subcategory == subcategory)
                              .length;

                      return Material(
                        color: Colors.white,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder:
                                    (BuildContext context) =>
                                        _SubcategoryDetailScreen(
                                          controller: controller,
                                          category: category,
                                          subcategory: subcategory,
                                        ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: <Widget>[
                                Text(
                                  '$index.',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1D2230),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        subcategory,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF1D2230),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$courseCount Courses',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF8B8B8B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward,
                                    color: Color(0xFF7B68EE),
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubcategoryDetailScreen extends StatelessWidget {
  const _SubcategoryDetailScreen({
    required this.controller,
    required this.category,
    required this.subcategory,
  });

  final AcademyController controller;
  final _CategoryItemData category;
  final String subcategory;

  @override
  Widget build(BuildContext context) {
    final String normalizedCategory = category.title.trim().toLowerCase();
    final String normalizedSubcategory = subcategory.trim().toLowerCase();

    final List<Course> matchedCourses = controller.courses
        .where((Course course) {
          return course.category.toLowerCase().contains(normalizedCategory) &&
              course.subcategory.toLowerCase().contains(normalizedSubcategory);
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
                    onPressed: () => Navigator.of(context).pop(),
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
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '$subcategory Courses',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Showing ${matchedCourses.length} Courses',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child:
                  matchedCourses.isEmpty
                      ? const Center(
                        child: Text(
                          'No courses found in this subcategory',
                          style: TextStyle(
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
    final String imageUrl =
        course.imageUrl ??
        'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=700&h=500&fit=crop';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          debugPrint('Selected course image: $imageUrl');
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
                    imageUrl,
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
                _formatPrice(course.price),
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

  Course? _bundleCourseTarget() {
    if (widget.controller.courses.isEmpty) {
      return null;
    }
    return widget.controller.courses.first;
  }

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
                          (BuildContext context) => StudentCourseOpenScreen(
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
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  final Course? targetCourse = _bundleCourseTarget();
                  if (targetCourse == null) {
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder:
                          (BuildContext context) => StudentCourseOpenScreen(
                            controller: widget.controller,
                            course: targetCourse,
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
                            _formatPrice(bundle.price),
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

class _AllBundlesScreen extends StatelessWidget {
  const _AllBundlesScreen({required this.controller});

  final AcademyController controller;

  @override
  Widget build(BuildContext context) {
    final List<Bundle> bundles = controller.bundles;

    return Scaffold(
      backgroundColor: const Color(0xFFEFF2F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF222222)),
        ),
        title: const Text(
          'All Bundles',
          style: TextStyle(
            color: Color(0xFF222222),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Showing ${bundles.length} Bundles',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111111),
              ),
            ),
          ),
          ...bundles.map((Bundle bundle) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  debugPrint('Selected all-bundles item: ${bundle.title}');
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder:
                          (BuildContext context) => BundleDetailScreen(
                            controller: controller,
                            bundle: bundle,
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
                          width: 110,
                          height: 78,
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
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              bundle.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1D2230),
                              ),
                            ),
                            const SizedBox(height: 8),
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
                                const SizedBox(width: 8),
                                const Text(
                                  '(0.0)',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatPrice(bundle.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A2130),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _WishlistTab extends StatefulWidget {
  const _WishlistTab({required this.controller});

  final AcademyController controller;

  @override
  State<_WishlistTab> createState() => _WishlistTabState();
}

class _WishlistTabState extends State<_WishlistTab> {
  Future<void> _showRemoveConfirmation(
    BuildContext context,
    Course course,
  ) async {
    final bool? shouldRemove = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Notifying'),
          content: const Text('Do you wish to remove this course?'),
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

    if (shouldRemove == true && mounted) {
      widget.controller.toggleWishlist(course.id);
      debugPrint('Removed course from wishlist: ${course.title}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Course> wishlist = widget.controller.courses
        .where((Course c) => widget.controller.isWishlisted(c.id))
        .toList(growable: false);

    final Widget header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'My Wishlist',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111111),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${wishlist.length} saved course${wishlist.length == 1 ? '' : 's'}',
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );

    if (wishlist.isEmpty) {
      return ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          header,
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 18, 16, 24),
            child: Center(child: Text('No courses in wishlist yet.')),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: wishlist.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return header;
        }

        final Course course = wishlist[index - 1];
        final String imageUrl =
            course.imageUrl ??
            'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=700&h=500&fit=crop';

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
                        controller: widget.controller,
                        course: course,
                      ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 112,
                      height: 84,
                      child: Image.network(
                        imageUrl,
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
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1F2937),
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
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${course.rating.toStringAsFixed(1)})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed:
                                () => _showRemoveConfirmation(context, course),
                            icon: const Icon(
                              Icons.close,
                              size: 16,
                              color: Color(0xFF9CA3AF),
                            ),
                            label: const Text(
                              'Remove from wishlist',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              backgroundColor: const Color(0xFFF4F5F8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder:
                    (BuildContext context) =>
                        StudentEditProfileScreen(controller: controller),
              ),
            );
          },
        ),
        _AccountActionTile(
          icon: Icons.key,
          title: 'Change Password',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder:
                    (BuildContext context) =>
                        StudentChangePasswordScreen(controller: controller),
              ),
            );
          },
        ),
        _AccountActionTile(
          icon: Icons.person_remove_alt_1_outlined,
          title: 'Delete Your Account',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder:
                    (BuildContext context) =>
                        StudentDeleteAccountScreen(controller: controller),
              ),
            );
          },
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
