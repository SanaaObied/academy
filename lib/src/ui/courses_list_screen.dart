// EXAMPLE: Complete Implementation of CoursesListScreen
// Copy this pattern for all other screens

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/academy_controller.dart';

class CoursesListScreen extends StatefulWidget {
  const CoursesListScreen({super.key});

  @override
  State<CoursesListScreen> createState() => _CoursesListScreenState();
}

class _CoursesListScreenState extends State<CoursesListScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Load courses data after build completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCourses();
    });
  }

  Future<void> _loadCourses() async {
    final controller = context.read<AcademyController>();
    // Note: courses are already loaded in home screen typically
    // but you can refresh them here if needed
    // await controller.fetchCourses();
  }

  List<Course> _getFilteredCourses(List<Course> courses) {
    return courses.where((course) {
      // Filter by category
      if (_selectedCategory != 'All' && course.category != _selectedCategory) {
        return false;
      }

      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return course.title.toLowerCase().contains(query) ||
            course.instructor.toLowerCase().contains(query) ||
            course.category.toLowerCase().contains(query);
      }

      return true;
    }).toList();
  }

  List<String> _getCategories(List<Course> courses) {
    final categories = <String>{'All'};
    for (final course in courses) {
      categories.add(course.category);
    }
    return categories.toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AcademyController>(
      builder: (context, controller, child) {
        final courses = controller.courses;
        final categories = _getCategories(courses);
        final filteredCourses = _getFilteredCourses(courses);

        return Scaffold(
          backgroundColor: const Color(0xFFF3F5F9),
          appBar: AppBar(
            title: const Text('Courses'),
            backgroundColor: const Color(0xFF213044),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search courses...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),

                // Category Filter
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = _selectedCategory == category;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() => _selectedCategory = category);
                          },
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Courses Grid/List
                Expanded(child: _buildCoursesList(filteredCourses, controller)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCoursesList(List<Course> courses, AcademyController controller) {
    if (courses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.school_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No courses found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    // Get screen width to determine grid layout
    final width = MediaQuery.of(context).size.width;
    int crossAxisCount = 1;
    if (width >= 700) crossAxisCount = 2;
    if (width >= 1200) crossAxisCount = 3;

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        return _CourseCard(
          course: course,
          isEnrolled: controller.isEnrolled(course.id),
          onEnroll: () => _handleEnrollment(course, controller),
        );
      },
    );
  }

  void _handleEnrollment(Course course, AcademyController controller) {
    // Toggle enrollment state
    if (controller.isEnrolled(course.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Already enrolled in this course')),
      );
    } else {
      // Enroll user
      controller.toggleEnrollment(course.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully enrolled in ${course.title}')),
      );
    }
  }
}

// Individual Course Card Component
class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.isEnrolled,
    required this.onEnroll,
  });

  final Course course;
  final bool isEnrolled;
  final VoidCallback onEnroll;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to course detail screen
        // Navigator.push(context, MaterialPageRoute(
        //   builder: (context) => CourseDetailScreen(course: course),
        // ));
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Course Image
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                color: Colors.grey[300],
                image:
                    course.imageUrl != null
                        ? DecorationImage(
                          image: NetworkImage(course.imageUrl!),
                          fit: BoxFit.cover,
                        )
                        : null,
              ),
              child:
                  course.imageUrl == null
                      ? const Center(
                        child: Icon(Icons.image, color: Colors.grey),
                      )
                      : null,
            ),

            // Course Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Category Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E7FF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        course.category,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6366F1),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Course Title
                    Expanded(
                      child: Text(
                        course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Instructor
                    Text(
                      'by ${course.instructor}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),

                    const SizedBox(height: 8),

                    // Rating
                    Row(
                      children: <Widget>[
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          course.rating.toString(),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Price (if available)
                    if (course.price != null)
                      Text(
                        course.price!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6366F1),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Enroll Button
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isEnrolled ? null : onEnroll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isEnrolled ? Colors.grey[300] : const Color(0xFF6366F1),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text(
                    isEnrolled ? 'Enrolled' : 'Enroll Now',
                    style: TextStyle(
                      fontSize: 12,
                      color: isEnrolled ? Colors.grey[700] : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
