import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../state/academy_controller.dart';
import 'course_detail_screen.dart';

class CoursesListScreen extends StatefulWidget {
  const CoursesListScreen({
    super.key,
    required this.controller,
    this.onDashboardTap,
    this.onManageCoursesTap,
  });

  final AcademyController controller;
  final VoidCallback? onDashboardTap;
  final VoidCallback? onManageCoursesTap;

  @override
  State<CoursesListScreen> createState() => _CoursesListScreenState();
}

class _CoursesListScreenState extends State<CoursesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  String _selectedInstructor = 'All';
  String _selectedPrice = 'All';

  static const List<String> _statusOptions = <String>[
    'All',
    'Active',
    'Upcoming',
    'Pending',
  ];

  static const List<String> _priceOptions = <String>['All', 'Free', 'Paid'];

  @override
  void initState() {
    super.initState();
    // Ensure filters are valid for current courses
    _validateFilters();
  }

  void _validateFilters() {
    // Reset invalid filter selections
    if (_selectedCategory != 'All' &&
        !widget.controller.courses.any(
          (c) => c.category == _selectedCategory,
        )) {
      _selectedCategory = 'All';
    }
    if (_selectedInstructor != 'All' &&
        !widget.controller.courses.any(
          (c) => c.instructor == _selectedInstructor,
        )) {
      _selectedInstructor = 'All';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _categories(List<Course> courses) {
    final Set<String> categories = <String>{'All'};
    for (final Course course in courses) {
      categories.add(course.category);
    }
    return categories.toList();
  }

  List<String> _instructors(List<Course> courses) {
    final Set<String> instructors = <String>{'All'};
    for (final Course course in courses) {
      instructors.add(course.instructor);
    }
    return instructors.toList();
  }

  String _courseStatus(Course course, int index) {
    final DateTime now = DateTime.now();
    if (course.liveClassAt != null && course.liveClassAt!.isAfter(now)) {
      return 'Upcoming';
    }
    if (course.progress <= 0.05 && index.isOdd) {
      return 'Pending';
    }
    return 'Active';
  }

  String _priceGroup(Course course) {
    final String? price = course.price?.trim();
    if (price == null || price.isEmpty || price.toLowerCase() == 'free') {
      return 'Free';
    }
    return 'Paid';
  }

  List<Course> _filteredCourses(List<Course> courses) {
    final String query = _searchController.text.trim().toLowerCase();
    return courses
        .asMap()
        .entries
        .where((MapEntry<int, Course> entry) {
          final int index = entry.key;
          final Course course = entry.value;

          if (_selectedCategory != 'All' &&
              course.category != _selectedCategory) {
            return false;
          }
          if (_selectedInstructor != 'All' &&
              course.instructor != _selectedInstructor) {
            return false;
          }
          if (_selectedPrice != 'All' &&
              _priceGroup(course) != _selectedPrice) {
            return false;
          }
          if (_selectedStatus != 'All' &&
              _courseStatus(course, index) != _selectedStatus) {
            return false;
          }
          if (query.isNotEmpty) {
            final String haystack =
                <String>[
                  course.title,
                  course.instructor,
                  course.category,
                  course.description,
                ].join(' ').toLowerCase();
            if (!haystack.contains(query)) {
              return false;
            }
          }
          return true;
        })
        .map((MapEntry<int, Course> entry) => entry.value)
        .toList(growable: false);
  }

  int _enrollmentCount(Course course, int index) {
    return math.max(1, ((course.lessons.length + index) % 4) + 1);
  }

  Future<void> _exportCourses(List<Course> courses) async {
    final String csv = <String>[
      'Title,Category,Instructor,Lessons,Status,Price',
      ...courses.asMap().entries.map((MapEntry<int, Course> entry) {
        final int index = entry.key;
        final Course course = entry.value;
        return '"${course.title}","${course.category}","${course.instructor}","${course.lessons.length}","${_courseStatus(course, index)}","${course.price ?? 'Free'}"';
      }),
    ].join('\n');

    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Course list copied as CSV text.')),
    );
  }

  Future<void> _openAddCourseDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (BuildContext context) =>
              _AddCourseDialog(controller: widget.controller),
    );
  }

  void _applyFilters() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? child) {
        final List<Course> courses = widget.controller.courses;

        // Show loading state if controller is loading or courses are empty and still loading
        if (widget.controller.isLoading && courses.isEmpty) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final List<Course> filteredCourses = _filteredCourses(courses);
        final List<String> categories = _categories(courses);
        final List<String> instructors = _instructors(courses);

        final int activeCourses =
            courses
                .asMap()
                .entries
                .where(
                  (MapEntry<int, Course> entry) =>
                      _courseStatus(entry.value, entry.key) == 'Active',
                )
                .length;
        final int upcomingCourses =
            courses
                .asMap()
                .entries
                .where(
                  (MapEntry<int, Course> entry) =>
                      _courseStatus(entry.value, entry.key) == 'Upcoming',
                )
                .length;
        final int pendingCourses =
            courses
                .asMap()
                .entries
                .where(
                  (MapEntry<int, Course> entry) =>
                      _courseStatus(entry.value, entry.key) == 'Pending',
                )
                .length;
        final int freeCourses =
            courses
                .where((Course course) => _priceGroup(course) == 'Free')
                .length;
        final int paidCourses =
            courses
                .where((Course course) => _priceGroup(course) == 'Paid')
                .length;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F6FB),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              children: <Widget>[
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool isCompactHeader = constraints.maxWidth < 820;

                    if (isCompactHeader) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              TextButton.icon(
                                onPressed: widget.onDashboardTap,
                                icon: const Icon(
                                  Icons.dashboard_outlined,
                                  size: 16,
                                ),
                                label: const Text('Dashboard'),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFF1F2937),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: widget.onManageCoursesTap,
                                icon: const Icon(
                                  Icons.menu_book_outlined,
                                  size: 16,
                                ),
                                label: const Text('Manage courses'),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFF1F2937),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: _openAddCourseDialog,
                                icon: const Icon(Icons.add, size: 16),
                                label: const Text('+ Add new course'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF6E7CFB),
                                  side: const BorderSide(
                                    color: Color(0xFF6E7CFB),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Row(
                            children: <Widget>[
                              Icon(Icons.grid_view_rounded, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Courses',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: <Widget>[
                        TextButton.icon(
                          onPressed: widget.onDashboardTap,
                          icon: const Icon(Icons.dashboard_outlined, size: 16),
                          label: const Text('Dashboard'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(width: 10),
                        TextButton.icon(
                          onPressed: widget.onManageCoursesTap,
                          icon: const Icon(Icons.menu_book_outlined, size: 16),
                          label: const Text('Manage courses'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.grid_view_rounded, size: 18),
                        const SizedBox(width: 8),
                        const Text(
                          'Courses',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: _openAddCourseDialog,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('+ Add new course'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF6E7CFB),
                            side: const BorderSide(color: Color(0xFF6E7CFB)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool wide = constraints.maxWidth >= 1100;
                    final double cardWidth =
                        wide
                            ? (constraints.maxWidth - 48) / 5
                            : math.max(180, (constraints.maxWidth - 24) / 2);

                    return Wrap(
                      spacing: 0,
                      runSpacing: 0,
                      children: <Widget>[
                        _buildMetricCard(
                          'Active courses',
                          activeCourses,
                          Icons.link_outlined,
                          cardWidth,
                        ),
                        _buildMetricCard(
                          'Upcoming courses',
                          upcomingCourses,
                          Icons.bolt_outlined,
                          cardWidth,
                        ),
                        _buildMetricCard(
                          'Pending courses',
                          pendingCourses,
                          Icons.bolt_outlined,
                          cardWidth,
                        ),
                        _buildMetricCard(
                          'Free courses',
                          freeCourses,
                          Icons.star_border_rounded,
                          cardWidth,
                        ),
                        _buildMetricCard(
                          'Paid courses',
                          paidCourses,
                          Icons.local_offer_outlined,
                          cardWidth,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE7EBF2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.fromLTRB(14, 16, 14, 8),
                        child: Text(
                          'COURSE LIST',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Wrap(
                          spacing: 14,
                          runSpacing: 10,
                          children: <Widget>[
                            if (categories.isNotEmpty)
                              _buildFilterField(
                                label: 'Categories',
                                value: _selectedCategory,
                                options: categories,
                                width: 310,
                                onChanged: (String? value) {
                                  if (value == null) return;
                                  setState(() => _selectedCategory = value);
                                },
                              ),
                            _buildFilterField(
                              label: 'Status',
                              value: _selectedStatus,
                              options: _statusOptions,
                              width: 200,
                              onChanged: (String? value) {
                                if (value == null) return;
                                setState(() => _selectedStatus = value);
                              },
                            ),
                            if (instructors.isNotEmpty)
                              _buildFilterField(
                                label: 'Instructor',
                                value: _selectedInstructor,
                                options: instructors,
                                width: 310,
                                onChanged: (String? value) {
                                  if (value == null) return;
                                  setState(() => _selectedInstructor = value);
                                },
                              ),
                            _buildFilterField(
                              label: 'Price',
                              value: _selectedPrice,
                              options: _priceOptions,
                              width: 200,
                              onChanged: (String? value) {
                                if (value == null) return;
                                setState(() => _selectedPrice = value);
                              },
                            ),
                            SizedBox(
                              width: 200,
                              height: 46,
                              child: ElevatedButton(
                                onPressed: _applyFilters,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6E7CFB),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                child: const Text('Filter'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                        child: LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            final bool isCompact = constraints.maxWidth < 760;

                            if (isCompact) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: ElevatedButton.icon(
                                      onPressed:
                                          () => _exportCourses(filteredCourses),
                                      icon: const Icon(
                                        Icons.download_outlined,
                                        size: 16,
                                      ),
                                      label: const Text('Export as CSV'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF6B7280,
                                        ),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: <Widget>[
                                      const Text(
                                        'Search:',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF344054),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: SizedBox(
                                          height: 36,
                                          child: TextField(
                                            controller: _searchController,
                                            onChanged: (_) => setState(() {}),
                                            decoration: InputDecoration(
                                              isDense: true,
                                              prefixIcon: const Icon(
                                                Icons.search,
                                                size: 18,
                                              ),
                                              suffixIcon: IconButton(
                                                icon: const Icon(
                                                  Icons.close,
                                                  size: 18,
                                                ),
                                                onPressed: () {
                                                  _searchController.clear();
                                                  setState(() {});
                                                },
                                              ),
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              border: OutlineInputBorder(
                                                borderSide: const BorderSide(
                                                  color: Color(0xFFE2E8F0),
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: const BorderSide(
                                                  color: Color(0xFFE2E8F0),
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            }

                            return Row(
                              children: <Widget>[
                                ElevatedButton.icon(
                                  onPressed:
                                      () => _exportCourses(filteredCourses),
                                  icon: const Icon(
                                    Icons.download_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Export as CSV'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF6B7280),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Search:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF344054),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                SizedBox(
                                  width: 260,
                                  height: 36,
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      prefixIcon: const Icon(
                                        Icons.search,
                                        size: 18,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.close, size: 18),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                        },
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                      border: OutlineInputBorder(
                                        borderSide: const BorderSide(
                                          color: Color(0xFFE2E8F0),
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(
                                          color: Color(0xFFE2E8F0),
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (filteredCourses.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: <Widget>[
                                Icon(
                                  Icons.school_outlined,
                                  size: 56,
                                  color: Color(0xFFCBD5E1),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No courses found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Try adjusting your search or filters',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF4F5E72),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              DataTable(
                                headingRowHeight: 44,
                                dataRowMinHeight: 70,
                                dataRowMaxHeight: 76,
                                columnSpacing: 24,
                                horizontalMargin: 14,
                                dividerThickness: 0.8,
                                showBottomBorder: true,
                                showCheckboxColumn: false,
                                headingTextStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF344054),
                                ),
                                dataTextStyle: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF111827),
                                ),
                                headingRowColor:
                                    const WidgetStatePropertyAll<Color>(
                                      Color(0xFFF9FAFB),
                                    ),
                                columns: const <DataColumn>[
                                  DataColumn(label: Text('#')),
                                  DataColumn(label: Text('Title')),
                                  DataColumn(label: Text('Category')),
                                  DataColumn(label: Text('Lesson and section')),
                                  DataColumn(label: Text('Enrolled student')),
                                  DataColumn(label: Text('Status')),
                                  DataColumn(label: Text('Price')),
                                  DataColumn(label: Text('Actions')),
                                ],
                                rows: filteredCourses
                                    .asMap()
                                    .entries
                                    .map((MapEntry<int, Course> entry) {
                                      final int index = entry.key;
                                      final Course course = entry.value;
                                      final String status = _courseStatus(
                                        course,
                                        index,
                                      );
                                      final int enrolled = _enrollmentCount(
                                        course,
                                        index,
                                      );
                                      final String price =
                                          course.price ?? 'Free';

                                      return DataRow(
                                        color: WidgetStatePropertyAll<Color>(
                                          index.isEven
                                              ? const Color(0xFFF9FAFB)
                                              : Colors.white,
                                        ),
                                        cells: <DataCell>[
                                          DataCell(Text('${index + 1}')),
                                          DataCell(
                                            InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              onTap: () {
                                                debugPrint(
                                                  'Opened category course detail: ${course.title}, image=${course.imageUrl ?? ''}',
                                                );
                                                Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder:
                                                        (
                                                          BuildContext context,
                                                        ) => CourseDetailScreen(
                                                          controller:
                                                              widget.controller,
                                                          course: course,
                                                        ),
                                                  ),
                                                );
                                              },
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 4,
                                                    ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: <Widget>[
                                                    Text(
                                                      course.title,
                                                      style: const TextStyle(
                                                        color: Color(
                                                          0xFF6E7CFB,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      'Instructor: ${course.instructor}',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        color: Color(
                                                          0xFF9CA3AF,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE5E7EB),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                course.category,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Color(0xFF374151),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                Text(
                                                  'Section: ${math.max(1, course.sections.length)}',
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Lesson: ${course.lessons.length}',
                                                ),
                                              ],
                                            ),
                                          ),
                                          DataCell(
                                            Text('Enrollments: $enrolled'),
                                          ),
                                          DataCell(
                                            _Badge(
                                              text: status,
                                              backgroundColor: switch (status) {
                                                'Upcoming' => const Color(
                                                  0xFFFDE68A,
                                                ),
                                                'Pending' => const Color(
                                                  0xFFFBCFE8,
                                                ),
                                                _ => const Color(0xFFA7F3D0),
                                              },
                                              textColor: switch (status) {
                                                'Upcoming' => const Color(
                                                  0xFF92400E,
                                                ),
                                                'Pending' => const Color(
                                                  0xFF9D174D,
                                                ),
                                                _ => const Color(0xFF065F46),
                                              },
                                            ),
                                          ),
                                          DataCell(
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                Text(
                                                  price,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Text(
                                                  '(Lifetime)',
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Color(0xFF9CA3AF),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          DataCell(
                                            PopupMenuButton<String>(
                                              icon: const Icon(
                                                Icons.more_horiz,
                                                size: 18,
                                                color: Color(0xFF6E7CFB),
                                              ),
                                              itemBuilder:
                                                  (BuildContext context) =>
                                                      const <
                                                        PopupMenuEntry<String>
                                                      >[
                                                        PopupMenuItem<String>(
                                                          value: 'edit',
                                                          child: Text('Edit'),
                                                        ),
                                                        PopupMenuItem<String>(
                                                          value: 'delete',
                                                          child: Text('Delete'),
                                                        ),
                                                      ],
                                              onSelected: (String value) {
                                                if (value == 'edit') {
                                                  // TODO: Implement edit
                                                } else if (value == 'delete') {
                                                  // TODO: Implement delete
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      );
                                    })
                                    .toList(growable: false),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  12,
                                  14,
                                  18,
                                ),
                                child: Wrap(
                                  spacing: 12,
                                  runSpacing: 10,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: <Widget>[
                                    Builder(
                                      builder: (BuildContext ctx) {
                                        final int total = courses.length;
                                        final int shown =
                                            filteredCourses.length;
                                        final int start = shown == 0 ? 0 : 1;
                                        final int end = shown;
                                        return Text(
                                          'Showing $start–$end of $total',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF4F5E72),
                                          ),
                                        );
                                      },
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        SizedBox(
                                          width: 40,
                                          height: 40,
                                          child: const Center(
                                            child: Icon(
                                              Icons.chevron_left_outlined,
                                              color: Color(0xFFCBD5E1),
                                            ),
                                          ),
                                        ),
                                        const Text('1'),
                                        SizedBox(
                                          width: 40,
                                          height: 40,
                                          child: const Center(
                                            child: Icon(
                                              Icons.chevron_right_outlined,
                                              color: Color(0xFFCBD5E1),
                                            ),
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricCard(
    String label,
    int value,
    IconData icon,
    double width,
  ) {
    final bool isCompact = width < 190;

    return SizedBox(
      width: width,
      child: Container(
        height: isCompact ? 120 : 128,
        padding: EdgeInsets.symmetric(vertical: isCompact ? 14 : 20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE7EBF2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              color: const Color(0xFF98A2B3),
              size: isCompact ? 20 : 22,
            ),
            SizedBox(height: isCompact ? 8 : 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value.toString(),
                style: TextStyle(
                  fontSize: isCompact ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ),
            SizedBox(height: isCompact ? 4 : 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isCompact ? 10 : 11,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterField({
    required String label,
    required String value,
    required List<String> options,
    required double width,
    required ValueChanged<String?> onChanged,
  }) {
    // Ensure value is in options, otherwise use first option
    final String displayValue =
        options.contains(value)
            ? value
            : (options.isNotEmpty ? options.first : value);

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
            ),
          ),
          DropdownButtonFormField<String>(
            value: displayValue,
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(2),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(2),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            items: options
                .map(
                  (String option) => DropdownMenuItem<String>(
                    value: option,
                    child: Text(option),
                  ),
                )
                .toList(growable: false),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.backgroundColor,
    required this.textColor,
  });

  final String text;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _AddCourseDialog extends StatefulWidget {
  const _AddCourseDialog({required this.controller});

  final AcademyController controller;

  @override
  State<_AddCourseDialog> createState() => _AddCourseDialogState();
}

/// Public helper to show the Add Course dialog from other screens.
Future<void> showAddCourseDialog(
  BuildContext context,
  AcademyController controller,
) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext ctx) => _AddCourseDialog(controller: controller),
  );
}

class _AddCourseDialogState extends State<_AddCourseDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _monthsController = TextEditingController();
  String _category = '3D Design';
  String _courseType = 'Online';
  String _level = 'Beginner';
  String _language = 'English';
  bool _freeCourse = false;
  bool _limitedTime = false;

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _monthsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a course title.')),
      );
      return;
    }

    if (_limitedTime && _monthsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter number of months for limited access.'),
        ),
      );
      return;
    }

    await widget.controller.createCourse(
      title: _titleController.text.trim(),
      category: _category,
      courseType: _courseType,
      level: _level,
      language: _language,
      isFreeCourse: _freeCourse,
      price: _priceController.text.trim(),
      limitedTime: _limitedTime,
      months: _monthsController.text.trim(),
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Course created successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create course'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Course title *',
                  hintText: 'Enter course title',
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool stackFields = constraints.maxWidth < 420;

                  final Widget categoryField = DropdownButtonFormField<String>(
                    value: _category,
                    isExpanded: true,
                    items: const <String>[
                          '3D Design',
                          'Graphic Design',
                          'Music',
                          'Web Design',
                          'Development',
                        ]
                        .map(
                          (String value) => DropdownMenuItem<String>(
                            value: value,
                            child: Text(value, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (String? value) {
                      if (value == null) return;
                      setState(() => _category = value);
                    },
                    decoration: const InputDecoration(
                      labelText: 'Category *',
                      hintText: 'Select a category',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  );

                  final Widget courseTypeField =
                      DropdownButtonFormField<String>(
                        value: _courseType,
                        isExpanded: true,
                        items: const <String>['Online', 'Offline', 'Hybrid']
                            .map(
                              (String value) => DropdownMenuItem<String>(
                                value: value,
                                child: Text(
                                  value,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (String? value) {
                          if (value == null) return;
                          setState(() => _courseType = value);
                        },
                        decoration: const InputDecoration(
                          labelText: 'Course type',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      );

                  if (stackFields) {
                    return Column(
                      children: <Widget>[
                        categoryField,
                        const SizedBox(height: 12),
                        courseTypeField,
                      ],
                    );
                  }

                  return Row(
                    children: <Widget>[
                      Expanded(child: categoryField),
                      const SizedBox(width: 12),
                      Expanded(child: courseTypeField),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool stackFields = constraints.maxWidth < 420;

                  final Widget levelField = DropdownButtonFormField<String>(
                    value: _level,
                    isExpanded: true,
                    items: const <String>[
                          'Beginner',
                          'Intermediate',
                          'Advanced',
                        ]
                        .map(
                          (String value) => DropdownMenuItem<String>(
                            value: value,
                            child: Text(value, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (String? value) {
                      if (value == null) return;
                      setState(() => _level = value);
                    },
                    decoration: const InputDecoration(
                      labelText: 'Level',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  );

                  final Widget languageField = DropdownButtonFormField<String>(
                    value: _language,
                    isExpanded: true,
                    items: const <String>['English', 'Arabic', 'French']
                        .map(
                          (String value) => DropdownMenuItem<String>(
                            value: value,
                            child: Text(value, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (String? value) {
                      if (value == null) return;
                      setState(() => _language = value);
                    },
                    decoration: const InputDecoration(
                      labelText: 'Language made in',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  );

                  if (stackFields) {
                    return Column(
                      children: <Widget>[
                        levelField,
                        const SizedBox(height: 16),
                        languageField,
                      ],
                    );
                  }

                  return Row(
                    children: <Widget>[
                      Expanded(child: levelField),
                      const SizedBox(width: 12),
                      Expanded(child: languageField),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool stackFields = constraints.maxWidth < 420;

                  final Widget priceField = TextField(
                    controller: _priceController,
                    enabled: !_freeCourse,
                    decoration: InputDecoration(
                      labelText: 'Course price (\$)',
                      hintText: _freeCourse ? 'Free course' : null,
                    ),
                  );

                  final Widget monthsField = TextField(
                    controller: _monthsController,
                    enabled: _limitedTime,
                    decoration: InputDecoration(
                      labelText: 'Number of month',
                      hintText: _limitedTime ? null : 'Enable limited time',
                    ),
                  );

                  if (stackFields) {
                    return Column(
                      children: <Widget>[
                        priceField,
                        const SizedBox(height: 16),
                        monthsField,
                      ],
                    );
                  }

                  return Row(
                    children: <Widget>[
                      Expanded(child: priceField),
                      const SizedBox(width: 12),
                      Expanded(child: monthsField),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _freeCourse,
                title: const Text('Check if this is a free course'),
                onChanged:
                    (bool value) => setState(() {
                      _freeCourse = value;
                      if (value) {
                        _priceController.clear();
                      }
                    }),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _limitedTime,
                title: const Text('Limited time'),
                onChanged:
                    (bool value) => setState(() {
                      _limitedTime = value;
                      if (!value) {
                        _monthsController.clear();
                      }
                    }),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Create course')),
      ],
    );
  }
}

// Individual Course Card Component
