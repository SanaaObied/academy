import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'dart:developer' as developer;

import '../models/models.dart';
import '../state/academy_controller.dart';
import 'admin_sidebar_panel.dart';
import '../platform/drive_picker.dart';
import 'courses_list_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key, required this.controller});

  final AcademyController controller;

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _selectedMenuItem = 'Dashboard';
  bool _showRightMenu = false;

  Widget _buildSelectedPage({
    required AcademyController controller,
    required UserProfile? user,
    required bool isWide,
  }) {
    switch (_selectedMenuItem) {
      case 'Courses':
        return CoursesListScreen(
          controller: controller,
          onDashboardTap: () => _setSelected('Dashboard'),
          onManageCoursesTap: () => _setSelected('Courses'),
        );
      default:
        return _buildDashboardPage(
          controller: controller,
          user: user,
          isWide: isWide,
        );
    }
  }

  Widget _buildDashboardPage({
    required AcademyController controller,
    required UserProfile? user,
    required bool isWide,
  }) {
    final int totalCourses = controller.courses.length;
    final int totalLessons = controller.courses.fold<int>(
      0,
      (int sum, Course course) => sum + course.lessons.length,
    );
    final int totalEnrollments = controller.enrolledCount;
    final int totalStudents = math.max(9, controller.enrolledCount + 3);

    final List<_StatCardData> stats = <_StatCardData>[
      _StatCardData(
        icon: Icons.menu_book_outlined,
        value: totalCourses.toString(),
        label: 'Number courses',
      ),
      _StatCardData(
        icon: Icons.play_circle_outline,
        value: totalLessons.toString(),
        label: 'Number of lessons',
      ),
      _StatCardData(
        icon: Icons.how_to_reg_outlined,
        value: totalEnrollments.toString(),
        label: 'Number of enrolment',
      ),
      _StatCardData(
        icon: Icons.groups_outlined,
        value: totalStudents.toString(),
        label: 'Number of student',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: <Widget>[
        _AdminContentCard(
          title: 'Admin Dashboard',
          subtitle: 'Welcome back, ${user?.name ?? 'John Doe'}',
          icon: Icons.dashboard_outlined,
        ),
        const SizedBox(height: 16),
        _Panel(
          height: isWide ? 128 : 248,
          child: _QuickActionsPanel(
            onAddCourse: () async {
              // Open the Add Course dialog directly from dashboard
              await showAddCourseDialog(context, controller);
            },
            onAddLesson: () {
              _setSelected('Courses');
            },
            onAddStudent: () => _showAddStudentDialog(context),
            onEnrolStudent: () => _showEnrolStudentDialog(context, controller),
          ),
        ),
        const SizedBox(height: 16),
        _Panel(
          height: 250,
          child: instrument(
            'RevenueChartCard',
            _RevenueChartCard(
              title: 'ADMIN REVENUE THIS YEAR',
              accent: const Color(0xFF6E7CFB),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildStatGrid(
          stats: stats,
          crossAxisCount: isWide ? 4 : 2,
          childAspectRatio: isWide ? 2.55 : 1.65,
        ),
        const SizedBox(height: 16),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                flex: 4,
                child: _Panel(
                  height: 330,
                  child: instrument(
                    'CourseOverviewCard',
                    _CourseOverviewCard(
                      activeCourses: totalCourses,
                      pendingCourses: math.max(
                        0,
                        controller.bundles.length - 4,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 6,
                child: _Panel(
                  height: 330,
                  child: instrument(
                    'WithdrawalCard',
                    _WithdrawalCard(courses: controller.courses),
                  ),
                ),
              ),
            ],
          )
        else ...<Widget>[
          _Panel(
            height: 280,
            child: instrument(
              'CourseOverviewCard',
              _CourseOverviewCard(
                activeCourses: totalCourses,
                pendingCourses: math.max(0, controller.bundles.length - 4),
                compact: true,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _Panel(
            height: 280,
            child: instrument(
              'WithdrawalCard',
              _WithdrawalCard(courses: controller.courses),
            ),
          ),
        ],
      ],
    );
  }

  void _setSelected(String item) {
    setState(() {
      _selectedMenuItem = item;
    });
    debugPrint('[ADMIN] Selected: $item');
  }

  Future<void> _showAddStudentDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder:
          (BuildContext dialogContext) => _AddStudentDialog(
            onSubmit: (
              String firstName,
              String lastName,
              String email,
              String password,
            ) {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Student $firstName added successfully.'),
                ),
              );
            },
          ),
    );
  }

  Future<void> _showEnrolStudentDialog(
    BuildContext context,
    AcademyController controller,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder:
          (BuildContext dialogContext) => _EnrolStudentDialog(
            courseTitles: controller.courses
                .map((Course course) => course.title)
                .toList(growable: false),
            onSubmit: (String userName, String courseTitle) {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$userName enrolled in $courseTitle.')),
              );
            },
          ),
    );
  }

  Future<void> _openManageProfilePage({
    required BuildContext context,
    required AcademyController controller,
    required UserProfile? user,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (BuildContext routeContext) => Scaffold(
              appBar: AppBar(
                title: const Text('Manage profile'),
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF213044),
                elevation: 0.5,
              ),
              body: SafeArea(
                child: _ManageProfileScreen(
                  controller: controller,
                  user: user,
                  onDashboardTap: () {
                    Navigator.of(routeContext).pop();
                    _setSelected('Dashboard');
                  },
                  onManageCoursesTap: () {
                    Navigator.of(routeContext).pop();
                    _setSelected('Courses');
                  },
                ),
              ),
            ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _selectedMenuItem = 'Dashboard';
    // Ensure there's always a default page and log initial state.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('[ADMIN] initial selected=$_selectedMenuItem');
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? child) {
        final AcademyController controller = widget.controller;
        final UserProfile? user = controller.user;
        final bool isWide = MediaQuery.of(context).size.width > 900;
        final Widget mainContent = _buildSelectedPage(
          controller: controller,
          user: user,
          isWide: isWide,
        );

        // Log current selection for debugging each rebuild.
        debugPrint('[ADMIN BUILD] selected=$_selectedMenuItem isWide=$isWide');

        if (isWide) {
          return Scaffold(
            backgroundColor: const Color(0xFFF3F5F9),
            appBar: AppBar(
              title: const Text('Academy Admin'),
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF213044),
              elevation: 0.5,
              actions: <Widget>[
                IconButton(
                  tooltip: 'Log out',
                  onPressed: () {
                    widget.controller.logout();
                  },
                  icon: const Icon(Icons.logout, size: 20),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Menu',
                  onPressed: () {
                    setState(() {
                      _showRightMenu = !_showRightMenu;
                    });
                  },
                  icon: Icon(_showRightMenu ? Icons.close : Icons.menu),
                ),
              ],
            ),
            body: SafeArea(
              child: Row(
                children: <Widget>[
                  Expanded(child: mainContent),
                  if (_showRightMenu)
                    AdminSidebarPanel(
                      user: user,
                      manageCoursesActive: _selectedMenuItem == 'Courses',
                      manageProfileActive:
                          _selectedMenuItem == 'Manage profile',
                      onDashboardTap: () {
                        _setSelected('Dashboard');
                        setState(() {
                          _showRightMenu = false;
                        });
                      },
                      onManageCoursesTap: () {
                        _setSelected('Courses');
                        setState(() {
                          _showRightMenu = false;
                        });
                      },
                      onManageProfileTap: () {
                        setState(() {
                          _showRightMenu = false;
                        });
                        _openManageProfilePage(
                          context: context,
                          controller: controller,
                          user: user,
                        );
                      },
                      onClose: () {
                        setState(() {
                          _showRightMenu = false;
                        });
                      },
                    ),
                ],
              ),
            ),
          );
        }

        // Mobile layout: use drawer
        return Scaffold(
          appBar: AppBar(
            title: const Text('Academy Admin'),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF213044),
            elevation: 0.5,
            actions: <Widget>[
              IconButton(
                tooltip: 'Log out',
                onPressed: () {
                  widget.controller.logout();
                },
                icon: const Icon(Icons.logout, size: 20),
              ),
            ],
          ),
          drawer: Drawer(
            child: SafeArea(
              child: AdminSidebarPanel(
                user: user,
                manageCoursesActive: _selectedMenuItem == 'Courses',
                manageProfileActive: _selectedMenuItem == 'Manage profile',
                onDashboardTap: () {
                  Navigator.of(context).maybePop();
                  _setSelected('Dashboard');
                },
                onManageCoursesTap: () {
                  Navigator.of(context).maybePop();
                  _setSelected('Courses');
                },
                onManageProfileTap: () async {
                  Navigator.of(context).maybePop();
                  await _openManageProfilePage(
                    context: context,
                    controller: controller,
                    user: user,
                  );
                },
              ),
            ),
          ),
          body: SafeArea(child: mainContent),
        );
      },
    );
  }

  Widget _buildStatGrid({
    required List<_StatCardData> stats,
    required int crossAxisCount,
    required double childAspectRatio,
  }) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: childAspectRatio,
      children: stats
          .map<Widget>(
            (_StatCardData data) => _Panel(child: _StatCard(data: data)),
          )
          .toList(growable: false),
    );
  }
}

class _AdminContentCard extends StatelessWidget {
  const _AdminContentCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE6EBF2)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 42, color: const Color(0xFF4F7CF6)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E2A3A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 14, color: Color(0xFF5B6577)),
            ),
          ],
        ),
      ),
    );
  }
}

Widget instrument(String name, Widget child) {
  return Builder(
    builder: (BuildContext context) {
      return developer.Timeline.timeSync(name, () => child);
    },
  );
}

class _CompactLeftMenu extends StatelessWidget {
  const _CompactLeftMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
              ),
              child: const Center(
                child: Icon(Icons.school, size: 24, color: Colors.white),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _sidebarItemsWithIcons.length,
              itemBuilder: (BuildContext context, int index) {
                final String label = _sidebarItemsWithIcons.keys.elementAt(
                  index,
                );
                final IconData icon = _sidebarItemsWithIcons[label]!;
                return Tooltip(
                  message: label,
                  child: Container(
                    height: 56,
                    alignment: Alignment.center,
                    child: IconButton(
                      icon: Icon(
                        icon,
                        size: 22,
                        color: const Color(0xFF5B6577),
                      ),
                      onPressed: () {},
                      tooltip: label,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Tooltip(
              message: 'Manage profile',
              child: IconButton(
                icon: const Icon(
                  Icons.settings_outlined,
                  size: 22,
                  color: Color(0xFF5B6577),
                ),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({required this.user, this.isCompact = false});

  final UserProfile? user;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(isCompact ? 0 : 12, 12, 0, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isCompact ? 0 : 2),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Container(
            height: 118,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFFF4FAFF), Color(0xFFEAF0FF)],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.png',
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  user?.name ?? 'John Doe',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Admin',
                  style: TextStyle(fontSize: 10, color: Color(0xFF5B6577)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const _SideSectionTitle(title: 'NAVIGATION'),
          const SizedBox(height: 4),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                ..._sidebarItemsWithIcons.keys.map(
                  (String label) => _SidebarItem(label: label),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: _SidebarItem(label: 'Manage profile'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  const _AdminTopBar({
    required this.user,
    this.onLogoTap,
    required this.onLogout,
  });

  final UserProfile? user;
  final VoidCallback? onLogoTap;
  final VoidCallback onLogout;

  String get _userInitials {
    final String name = (user?.name ?? 'John Doe').trim();
    final List<String> parts = name.split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return 'JD';
    }
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  Widget _buildUtilityIcon(IconData icon, {double size = 18}) {
    return Icon(icon, size: size, color: const Color(0xFFC4CEDB));
  }

  Widget _buildLanguageSelector() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Text(
          'A',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFFB9C4D1),
          ),
        ),
        const SizedBox(width: 2),
        const Text(
          'Z',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFFB9C4D1),
          ),
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 16,
          color: Color(0xFFB9C4D1),
        ),
      ],
    );
  }

  Widget _buildUserAvatar() {
    if (user?.photoUrl != null && user!.photoUrl!.isNotEmpty) {
      // Display user's personal photo
      return CircleAvatar(
        radius: 16,
        backgroundColor: Colors.white,
        child: ClipOval(
          child: Image.network(
            user!.photoUrl!,
            width: 32,
            height: 32,
            fit: BoxFit.cover,
            errorBuilder: (
              BuildContext context,
              Object error,
              StackTrace? stackTrace,
            ) {
              return Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF4B7FFF),
                ),
                child: Center(
                  child: Text(
                    _userInitials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    } else {
      // Display initials
      return CircleAvatar(
        radius: 16,
        backgroundColor: const Color(0xFF4B7FFF),
        child: Text(
          _userInitials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(color: Color(0xFF343C49)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          GestureDetector(
            onTap: onLogoTap,
            child: Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Academy',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          PopupMenuButton<String>(
            onSelected: (String value) {
              // TODO: Handle menu selections
            },
            itemBuilder:
                (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'add_course',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.shopping_cart_outlined, size: 18),
                        SizedBox(width: 12),
                        Text('Add course'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'add_lesson',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.play_circle_outline, size: 18),
                        SizedBox(width: 12),
                        Text('Add lesson'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'add_student',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.person_add_outlined, size: 18),
                        SizedBox(width: 12),
                        Text('Add student'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'enrol_student',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.assignment_outlined, size: 18),
                        SizedBox(width: 12),
                        Text('Enrol student'),
                      ],
                    ),
                  ),
                ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 22),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFB6C0CE), width: 1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            child: const Text(
              'Visit website',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ),
          const Spacer(),
          _buildLanguageSelector(),
          const SizedBox(width: 18),
          _buildUtilityIcon(Icons.smart_toy_outlined, size: 18),
          const SizedBox(width: 18),
          _buildUtilityIcon(Icons.apps_rounded, size: 18),
          const SizedBox(width: 18),
          _buildUtilityIcon(Icons.help_outline_rounded, size: 18),
          const SizedBox(width: 18),
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              _buildUtilityIcon(Icons.notifications_none_rounded, size: 19),
              Positioned(
                right: -1,
                top: -1,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF5D73),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          PopupMenuButton<String>(
            tooltip: 'Account',
            onSelected: (String value) {
              if (value == 'logout') {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  onLogout();
                });
              }
            },
            itemBuilder:
                (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.logout, size: 18),
                        SizedBox(width: 8),
                        Text('Log out'),
                      ],
                    ),
                  ),
                ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: const BoxDecoration(color: Color(0xFF3D4553)),
              child: Row(
                children: <Widget>[
                  _buildUserAvatar(),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        user?.name ?? 'John Doe',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'Admin',
                        style: TextStyle(fontSize: 9, color: Color(0xFFCFD7E2)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarMenuItem extends StatelessWidget {
  const _SidebarMenuItem({
    required this.label,
    required this.icon,
    required this.isLast,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool isLast;
  final bool isSelected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSelected(label),
        highlightColor: const Color(0xFFF0F4FB),
        splashColor: const Color(0xFFE8ECF2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF5F8FF) : Colors.transparent,
            border:
                isSelected
                    ? Border(
                      left: BorderSide(
                        color: const Color(0xFF6A4EEB),
                        width: 3,
                      ),
                    )
                    : null,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 20,
                color:
                    isSelected
                        ? const Color(0xFF6A4EEB)
                        : const Color(0xFF718096),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color:
                        isSelected
                            ? const Color(0xFF2D3748)
                            : const Color(0xFF4A5568),
                  ),
                ),
              ),
              if (!isLast)
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color:
                      isSelected
                          ? const Color(0xFF6A4EEB)
                          : const Color(0xFFCBD5E0),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManageProfileScreen extends StatelessWidget {
  const _ManageProfileScreen({
    required this.controller,
    required this.user,
    required this.onDashboardTap,
    required this.onManageCoursesTap,
  });

  final AcademyController controller;
  final UserProfile? user;
  final VoidCallback onDashboardTap;
  final VoidCallback onManageCoursesTap;

  String _firstName(UserProfile? profile) {
    final String fullName = (profile?.name ?? 'John Doe').trim();
    final List<String> parts = fullName.split(RegExp(r'\s+'));
    return parts.isEmpty ? 'John' : parts.first;
  }

  String _lastName(UserProfile? profile) {
    final String fullName = (profile?.name ?? 'John Doe').trim();
    final List<String> parts = fullName.split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.last : 'Doe';
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7EBF2)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _labelField(String label, {String? initialValue, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: initialValue,
          maxLines: maxLines,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: const BorderSide(color: Color(0xFFE1E7F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: const BorderSide(color: Color(0xFFE1E7F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: const BorderSide(color: Color(0xFF67C0D9)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBasicInfoCard(BuildContext context, UserProfile? profile) {
    return _sectionCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'BASIC INFO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4F5E72),
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool stackNames = constraints.maxWidth < 420;
                if (stackNames) {
                  return Column(
                    children: <Widget>[
                      _labelField(
                        'First name',
                        initialValue: _firstName(profile),
                      ),
                      const SizedBox(height: 12),
                      _labelField(
                        'Last name',
                        initialValue: _lastName(profile),
                      ),
                    ],
                  );
                }
                return Row(
                  children: <Widget>[
                    Expanded(
                      child: _labelField(
                        'First name',
                        initialValue: _firstName(profile),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _labelField(
                        'Last name',
                        initialValue: _lastName(profile),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            _labelField(
              'Email',
              initialValue: profile?.email ?? 'admin@example.com',
            ),
            const SizedBox(height: 12),
            _labelField(
              'Facebook link',
              initialValue: 'http://www.facebook.com/admin',
            ),
            const SizedBox(height: 12),
            _labelField(
              'Twitter link',
              initialValue: 'http://www.twitter.com/mobins',
            ),
            const SizedBox(height: 12),
            _labelField(
              'Linkedin link',
              initialValue: 'http://www.linkedin.com/admin',
            ),
            const SizedBox(height: 12),
            _labelField(
              'A short title about yourself',
              initialValue:
                  'Adobe Certified Instructor & Adobe Certified Expert',
            ),
            const SizedBox(height: 12),
            _labelField(
              'Skills',
              initialValue: 'Write your skill and click the enter button',
            ),
            const SizedBox(height: 12),
            const Text(
              'Biography',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE1E7F0)),
                color: Colors.white,
              ),
              child: TextFormField(
                initialValue:
                    'Sharing is who I am, and teaching is where I am at my best. I want to carry what I\'ve shown you into a bright future.',
                maxLines: 7,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Photo (The image size should be any square image)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool stackPhotoControls = constraints.maxWidth < 520;
                final Widget filePicker = Expanded(
                  child: Container(
                    height: 38,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE1E7F0)),
                    ),
                    child: const Text(
                      'Choose file',
                      style: TextStyle(fontSize: 12, color: Color(0xFF516075)),
                    ),
                  ),
                );

                final Widget browseButton = SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE1E7F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    child: const Text('Browse'),
                  ),
                );

                if (stackPhotoControls) {
                  return Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: const Color(0xFF3767F6),
                            child: Text(
                              (profile?.name ?? 'John Doe')
                                  .trim()
                                  .split(RegExp(r'\\s+'))
                                  .map(
                                    (String part) =>
                                        part.isNotEmpty ? part[0] : '',
                                  )
                                  .take(2)
                                  .join()
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          filePicker,
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(width: double.infinity, child: browseButton),
                    ],
                  );
                }

                return Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFF3767F6),
                      child: Text(
                        (profile?.name ?? 'John Doe')
                            .trim()
                            .split(RegExp(r'\\s+'))
                            .map(
                              (String part) => part.isNotEmpty ? part[0] : '',
                            )
                            .take(2)
                            .join()
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    filePicker,
                    const SizedBox(width: 10),
                    browseButton,
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Profile update is mocked for the frontend demo.',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6E73F5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child: const Text('Update profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordCard(BuildContext context) {
    return _sectionCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _labelField('Current password'),
            const SizedBox(height: 12),
            _labelField('New password'),
            const SizedBox(height: 12),
            _labelField('Confirm new password'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Password update is mocked for the frontend demo.',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF42B5D6),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child: const Text('Update password'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminInfoCard(UserProfile? profile) {
    return _sectionCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'ADMIN INFO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4F5E72),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF6A4EEB),
                  child: Text(
                    (profile?.name ?? 'Admin')
                        .trim()
                        .split(RegExp(r'\\s+'))
                        .map((String part) => part.isNotEmpty ? part[0] : '')
                        .take(2)
                        .join()
                        .toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        profile?.name ?? 'Admin',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile?.role ?? 'admin',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4FB),
                border: Border.all(color: const Color(0xFF6A4EEB), width: 1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Email',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4F5E72),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile?.email ?? 'admin@academy.com',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5E6),
                border: Border.all(color: const Color(0xFFD4A574), width: 1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Status',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4F5E72),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF48BB78),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Active Administrator',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF2D3748),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ManageProfileEditor(
      controller: controller,
      profile: user ?? controller.user,
    );
  }
}

class _ManageProfileEditor extends StatefulWidget {
  const _ManageProfileEditor({required this.controller, required this.profile});

  final AcademyController controller;
  final UserProfile? profile;

  @override
  State<_ManageProfileEditor> createState() => _ManageProfileEditorState();
}

class _ManageProfileEditorState extends State<_ManageProfileEditor> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _facebookController;
  late final TextEditingController _twitterController;
  late final TextEditingController _linkedinController;
  late final TextEditingController _titleController;
  late final TextEditingController _skillsController;
  late final TextEditingController _biographyController;
  late final TextEditingController _currentPasswordController;
  late final TextEditingController _newPasswordController;
  late final TextEditingController _confirmPasswordController;

  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    final UserProfile? profile = widget.profile;
    _firstNameController = TextEditingController(
      text: _splitName(profile?.name).first,
    );
    _lastNameController = TextEditingController(
      text: _splitName(profile?.name).last,
    );
    _emailController = TextEditingController(
      text: profile?.email ?? 'admin@example.com',
    );
    _facebookController = TextEditingController(
      text: 'http://www.facebook.com/admin',
    );
    _twitterController = TextEditingController(
      text: 'http://www.twitter.com/mobins',
    );
    _linkedinController = TextEditingController(
      text: 'http://www.linkedin.com/admin',
    );
    _titleController = TextEditingController(
      text: 'Adobe Certified Instructor & Adobe Certified Expert',
    );
    _skillsController = TextEditingController(
      text: 'Write your skill and click the enter button',
    );
    _biographyController = TextEditingController(
      text:
          'Sharing is who I am, and teaching is where I am at my best. I want to carry what I\'ve shown you into a bright future.',
    );
    _currentPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _photoUrl = profile?.photoUrl;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _facebookController.dispose();
    _twitterController.dispose();
    _linkedinController.dispose();
    _titleController.dispose();
    _skillsController.dispose();
    _biographyController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  List<String> _splitName(String? fullName) {
    final List<String> parts = (fullName ?? 'John Doe').trim().split(
      RegExp(r'\s+'),
    );
    if (parts.isEmpty) {
      return <String>['John', 'Doe'];
    }
    if (parts.length == 1) {
      return <String>[parts.first, 'Doe'];
    }
    return <String>[parts.first, parts.last];
  }

  String _initials(String? fullName) {
    final List<String> parts = _splitName(fullName);
    return parts
        .map((String part) => part.isNotEmpty ? part[0] : '')
        .take(2)
        .join()
        .toUpperCase();
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7EBF2)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: const BorderSide(color: Color(0xFFE1E7F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: const BorderSide(color: Color(0xFFE1E7F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: const BorderSide(color: Color(0xFF67C0D9)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickPhoto() async {
    final String? selected = await pickDriveFile(context);
    if (selected == null || !mounted) {
      return;
    }
    setState(() {
      _photoUrl = selected;
    });
  }

  ImageProvider? _profileImageProvider(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.startsWith('data:')) {
      final UriData data = UriData.parse(value);
      return MemoryImage(data.contentAsBytes());
    }

    return NetworkImage(value);
  }

  Future<void> _updateProfile() async {
    try {
      await widget.controller.updateAdminProfile(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        photoUrl: _photoUrl ?? '',
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _updatePassword() async {
    try {
      await widget.controller.updateAdminPassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
        confirmPassword: _confirmPasswordController.text,
      );
      if (!mounted) {
        return;
      }
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Widget _basicInfoCard(UserProfile? profile) {
    return _sectionCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'BASIC INFO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4F5E72),
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool stackNames = constraints.maxWidth < 420;
                if (stackNames) {
                  return Column(
                    children: <Widget>[
                      _field('First name', _firstNameController),
                      const SizedBox(height: 12),
                      _field('Last name', _lastNameController),
                    ],
                  );
                }
                return Row(
                  children: <Widget>[
                    Expanded(child: _field('First name', _firstNameController)),
                    const SizedBox(width: 12),
                    Expanded(child: _field('Last name', _lastNameController)),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            _field('Email', _emailController),
            const SizedBox(height: 12),
            _field('Facebook link', _facebookController),
            const SizedBox(height: 12),
            _field('Twitter link', _twitterController),
            const SizedBox(height: 12),
            _field('Linkedin link', _linkedinController),
            const SizedBox(height: 12),
            _field('A short title about yourself', _titleController),
            const SizedBox(height: 12),
            _field('Skills', _skillsController),
            const SizedBox(height: 12),
            const Text(
              'Biography',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE1E7F0)),
                color: Colors.white,
              ),
              child: TextFormField(
                controller: _biographyController,
                maxLines: 7,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Photo (The image size should be any square image)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool stackPhotoControls = constraints.maxWidth < 520;
                final Widget preview = CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFF3767F6),
                  backgroundImage: _profileImageProvider(_photoUrl),
                  child:
                      _photoUrl != null && _photoUrl!.isNotEmpty
                          ? null
                          : Text(
                            _initials(profile?.name),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                );

                final Widget filePicker = Expanded(
                  child: Container(
                    height: 38,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE1E7F0)),
                    ),
                    child: Text(
                      _photoUrl == null || _photoUrl!.isEmpty
                          ? 'Choose file'
                          : 'Selected image',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF516075),
                      ),
                    ),
                  ),
                );

                final Widget browseButton = SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    onPressed: _pickPhoto,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE1E7F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    child: const Text('Browse'),
                  ),
                );

                if (stackPhotoControls) {
                  return Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          preview,
                          const SizedBox(width: 10),
                          filePicker,
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(width: double.infinity, child: browseButton),
                    ],
                  );
                }

                return Row(
                  children: <Widget>[
                    preview,
                    const SizedBox(width: 10),
                    filePicker,
                    const SizedBox(width: 10),
                    browseButton,
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6E73F5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child: const Text('Update profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _passwordCard() {
    return _sectionCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _field('Current password', _currentPasswordController),
            const SizedBox(height: 12),
            _field('New password', _newPasswordController),
            const SizedBox(height: 12),
            _field('Confirm new password', _confirmPasswordController),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: _updatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF42B5D6),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child: const Text('Update password'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _adminInfoCard(UserProfile? profile) {
    return _sectionCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'ADMIN INFO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4F5E72),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF6A4EEB),
                  backgroundImage: _profileImageProvider(_photoUrl),
                  child:
                      _photoUrl != null && _photoUrl!.isNotEmpty
                          ? null
                          : Text(
                            _initials(profile?.name),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        profile?.name ?? 'Admin',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile?.role ?? 'admin',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4FB),
                border: Border.all(color: const Color(0xFF6A4EEB), width: 1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Email',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4F5E72),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile?.email ?? 'admin@academy.com',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5E6),
                border: Border.all(color: const Color(0xFFD4A574), width: 1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Status',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4F5E72),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF48BB78),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Active Administrator',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF2D3748),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? child) {
        final UserProfile? profile = widget.controller.user ?? widget.profile;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 52,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                color: Colors.white,
                child: const Row(
                  children: <Widget>[
                    Icon(
                      Icons.manage_accounts_outlined,
                      size: 18,
                      color: Color(0xFF2D3748),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Manage profile',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool isNarrow = constraints.maxWidth < 900;
                  if (isNarrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _basicInfoCard(profile),
                        const SizedBox(height: 12),
                        _passwordCard(),
                        const SizedBox(height: 12),
                        _adminInfoCard(profile),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 7, child: _basicInfoCard(profile)),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 5,
                        child: Column(
                          children: <Widget>[
                            _passwordCard(),
                            const SizedBox(height: 12),
                            _adminInfoCard(profile),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MobileDashboardPage extends StatelessWidget {
  const _MobileDashboardPage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: children);
  }
}

class _LeftImageNavPanel extends StatelessWidget {
  _LeftImageNavPanel({required this.user, this.onClose});

  final UserProfile? user;
  final VoidCallback? onClose;

  String get _userInitials {
    final String name = (user?.name ?? 'John Doe').trim();
    final List<String> parts = name.split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return 'JD';
    }
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  Widget _buildNavIcon(IconData icon, {required bool active}) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEAF0FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 16,
        color: active ? const Color(0xFF6E7CFB) : const Color(0xFF64748B),
      ),
    );
  }

  Widget _buildNavTile({
    required String label,
    required IconData icon,
    required bool active,
    bool showChevron = false,
    bool showBadge = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Container(
        decoration: BoxDecoration(
          color: active ? const Color(0xFFEAF0FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          dense: true,
          minLeadingWidth: 36,
          horizontalTitleGap: 12,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 2,
          ),
          leading: _buildNavIcon(icon, active: active),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? const Color(0xFF5E6FF4) : const Color(0xFF516075),
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showBadge)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF5D73),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '3',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (showChevron) ...<Widget>[
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_right_rounded,
                  size: 18,
                  color: Color(0xFFB1BAC8),
                ),
              ],
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  final List<_NavItem> _items = <_NavItem>[
    const _NavItem('Enrollments', Icons.hub_outlined),
    const _NavItem('Report', Icons.inventory_2_outlined),
    const _NavItem('Affiliate', Icons.bolt_outlined),
    const _NavItem('Users', Icons.people_outline, chevron: true),
    const _NavItem('Offline payment', Icons.payments_outlined),
    const _NavItem('Message', Icons.chat_bubble_outline),
    const _NavItem('Newsletter', Icons.mail_outline, chevron: true),
    const _NavItem('Contact', Icons.contacts_outlined, badge: true),
    const _NavItem('Blog', Icons.article_outlined, chevron: true),
    const _NavItem(
      'Customer support',
      Icons.support_agent_outlined,
      chevron: true,
    ),
    const _NavItem('Addons', Icons.add_circle_outline),
    const _NavItem('Themes', Icons.brush_outlined),
    const _NavItem('Settings', Icons.tune_outlined, chevron: true),
  ];

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFF6FBFF), Color(0xFFFDFEFF)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -26,
            right: -18,
            child: Container(
              width: 118,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: <Color>[
                    const Color(0xFFB9D6FF).withValues(alpha: 0.22),
                    const Color(0xFF83B4FF).withValues(alpha: 0.06),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -4,
            left: 18,
            child: Container(
              width: 168,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: <Color>[
                    const Color(0xFFAED0FF).withValues(alpha: 0.14),
                    const Color(0xFFEAF3FF).withValues(alpha: 0.08),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close, size: 18, color: Color(0xFF98A5B7)),
              onPressed: onClose,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const SizedBox(height: 4),
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: const Color(0xFF2F6BFF),
                    child: Text(
                      _userInitials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user?.name ?? 'John Doe',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Admin',
                  style: TextStyle(fontSize: 11, color: Color(0xFF4F5E72)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 264,
      margin: const EdgeInsets.fromLTRB(12, 12, 0, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeader(context),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'NAVIGATION',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: Color(0xFF7D8AA0),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(top: 2, bottom: 8),
              itemCount: _items.length,
              separatorBuilder:
                  (BuildContext context, int index) =>
                      const SizedBox(height: 1),
              itemBuilder: (BuildContext context, int index) {
                final _NavItem item = _items[index];
                return _buildNavTile(
                  label: item.label,
                  icon: item.icon,
                  active: item.active,
                  showChevron: item.chevron,
                  showBadge: item.badge,
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F8FC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE8EDF3)),
              ),
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.settings_outlined,
                    size: 18,
                    color: Color(0xFF6C7483),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Manage profile',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Color(0xFFB8C1CC),
                    ),
                    onPressed: () {},
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(
    this.label,
    this.icon, {
    this.active = false,
    this.chevron = false,
    this.badge = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool chevron;
  final bool badge;
}

class _RevenueChartCard extends StatelessWidget {
  const _RevenueChartCard({
    required this.title,
    required this.accent,
    this.compact = false,
  });

  final String title;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        12,
        compact ? 12 : 14,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CustomPaint(
              painter: _RevenueChartPainter(accent: accent, compact: compact),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueChartPainter extends CustomPainter {
  _RevenueChartPainter({required this.accent, this.compact = false});

  final Color accent;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint =
        Paint()
          ..color = const Color(0xFFEDEFF4)
          ..strokeWidth = 1;
    final Paint linePaint =
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2;
    final Paint fillPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              accent.withValues(alpha: 0.38),
              accent.withValues(alpha: 0.02),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    const List<double> ticks = <double>[
      0.0,
      0.09,
      0.18,
      0.27,
      0.36,
      0.45,
      0.54,
      0.63,
      0.72,
      0.81,
      0.90,
      1.0,
    ];
    for (final double t in ticks) {
      final double dx = size.width * t;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
    }

    final List<Offset> points = <Offset>[
      Offset(0, size.height * 0.98),
      Offset(size.width * 0.06, size.height * 0.98),
      Offset(size.width * 0.18, size.height * 0.98),
      Offset(size.width * 0.30, size.height * 0.98),
      Offset(size.width * 0.38, size.height * 0.72),
      Offset(size.width * 0.44, size.height * 0.26),
      Offset(size.width * 0.50, size.height * 0.04),
      Offset(size.width * 0.56, size.height * 0.28),
      Offset(size.width * 0.64, size.height * 0.72),
      Offset(size.width * 0.72, size.height * 0.98),
      Offset(size.width * 0.84, size.height * 0.98),
      Offset(size.width, size.height * 0.98),
    ];

    final Path areaPath = Path()..moveTo(0, size.height * 0.98);
    final Path curvePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final Offset current = points[i];
      final Offset next = points[i + 1];
      final Offset control1 = Offset(
        current.dx + (next.dx - current.dx) / 3,
        current.dy,
      );
      final Offset control2 = Offset(
        next.dx - (next.dx - current.dx) / 3,
        next.dy,
      );
      curvePath.cubicTo(
        control1.dx,
        control1.dy,
        control2.dx,
        control2.dy,
        next.dx,
        next.dy,
      );
    }
    areaPath.addPath(curvePath, Offset.zero);
    areaPath
      ..lineTo(size.width, size.height * 0.98)
      ..close();

    canvas.drawPath(areaPath, fillPaint);
    canvas.drawPath(curvePath, linePaint);

    final TextPainter monthPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );
    const List<String> months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    for (int index = 0; index < months.length; index++) {
      if (compact && index % 2 == 1) {
        continue;
      }
      final double dx = size.width * (index / 11);
      monthPainter.text = TextSpan(
        text: months[index],
        style: TextStyle(
          fontSize: compact ? 7 : 8,
          color: const Color(0xFF8892A6),
        ),
      );
      monthPainter.layout();
      monthPainter.paint(
        canvas,
        Offset(
          dx - monthPainter.width / 2,
          size.height - monthPainter.height - 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RevenueChartPainter oldDelegate) {
    return oldDelegate.accent != accent;
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});

  final _StatCardData data;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(data.icon, size: 22, color: const Color(0xFF8E99AB)),
          const SizedBox(height: 8),
          Text(
            data.value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            data.label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF8590A2)),
          ),
        ],
      ),
    );
  }
}

class _CourseOverviewCard extends StatelessWidget {
  const _CourseOverviewCard({
    required this.activeCourses,
    required this.pendingCourses,
    this.compact = false,
  });

  final int activeCourses;
  final int pendingCourses;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double progress =
        activeCourses == 0
            ? 0
            : activeCourses / (activeCourses + pendingCourses + 1);
    return Padding(
      padding: EdgeInsets.all(compact ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'COURSE OVERVIEW',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Center(
              child: SizedBox(
                width: compact ? 140 : 180,
                height: compact ? 140 : 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: compact ? 120 : 160,
                      height: compact ? 120 : 160,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: compact ? 8 : 10,
                        backgroundColor: const Color(0xFFEAF0F4),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF10CFA0),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          activeCourses.toString(),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Active courses',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF7C8798),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _MiniMetric(
                icon: Icons.trending_up,
                value: activeCourses.toString(),
                label: 'Active courses',
                color: const Color(0xFF10CFA0),
              ),
              _MiniMetric(
                icon: Icons.trending_down,
                value: pendingCourses.toString(),
                label: 'Pending courses',
                color: const Color(0xFFF6A623),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WithdrawalCard extends StatelessWidget {
  const _WithdrawalCard({required this.courses, this.compact = false});

  final List<Course> courses;
  final bool compact;

  @override
  Widget build(BuildContext context) {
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
          const Text(
            'REQUESTED WITHDRAWAL',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF90A0B4),
                            ),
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
                        const Text(
                          'Requested withdrawal amount',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF90A0B4),
                          ),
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

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.height});

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final Widget surface = Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );

    return surface;
  }
}

class _SideSectionTitle extends StatelessWidget {
  const _SideSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF9AA5B8),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),
        child: Row(
          children: <Widget>[
            const Icon(
              Icons.circle_outlined,
              size: 10,
              color: Color(0xFF7C8899),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 11, color: Color(0xFF455366)),
              ),
            ),
            const Icon(Icons.chevron_right, size: 16, color: Color(0xFF9BA6B8)),
          ],
        ),
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {},
      icon: Icon(icon, size: 18, color: const Color(0xFF748094)),
      splashRadius: 18,
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF808A9A)),
        ),
      ],
    );
  }
}

class _StatCardData {
  const _StatCardData({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;
}

class _AddStudentDialog extends StatefulWidget {
  const _AddStudentDialog({required this.onSubmit});

  final void Function(
    String firstName,
    String lastName,
    String email,
    String password,
  )
  onSubmit;

  @override
  State<_AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<_AddStudentDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController(
    text: 'admin@example.com',
  );
  final TextEditingController _passwordController = TextEditingController(
    text: '1234',
  );

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    widget.onSubmit(
      _firstNameController.text.trim(),
      _lastNameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    bool required = false,
    Color? fillColor,
  }) {
    return InputDecoration(
      label: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(color: Color(0xFF5F6B79), fontSize: 15),
          children:
              required
                  ? const <InlineSpan>[
                    TextSpan(
                      text: '*',
                      style: TextStyle(color: Color(0xFFE74C3C)),
                    ),
                  ]
                  : const <InlineSpan>[],
        ),
      ),
      filled: fillColor != null,
      fillColor: fillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFD5DBE5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFD5DBE5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFF7D8DFF)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double dialogWidth = math.min(screenSize.width - 24, 620);
    final double dialogHeight = math.min(screenSize.height - 24, 760);

    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      child: SizedBox(
        width: dialogWidth,
        height: dialogHeight,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 8, 12),
              child: Row(
                children: <Widget>[
                  const Text(
                    'Add student',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5F6B79),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF757575)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFD2D8E2)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TextFormField(
                        controller: _firstNameController,
                        decoration: _fieldDecoration(
                          label: 'First name',
                          required: true,
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'First name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _lastNameController,
                        decoration: _fieldDecoration(label: 'Last name'),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _fieldDecoration(
                          label: 'Email',
                          required: true,
                          fillColor: const Color(0xFFE5EEF9),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!value.contains('@')) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: _fieldDecoration(
                          label: 'Password',
                          required: true,
                          fillColor: const Color(0xFFE5EEF9),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Password is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6574F7),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              elevation: 3,
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'Submit',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFD2D8E2)),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
              child: Row(
                children: <Widget>[
                  const Spacer(),
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B7685),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'Close',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w500,
                          ),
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
    );
  }
}

class _EnrolStudentDialog extends StatefulWidget {
  const _EnrolStudentDialog({
    required this.courseTitles,
    required this.onSubmit,
  });

  final List<String> courseTitles;
  final void Function(String userName, String courseTitle) onSubmit;

  @override
  State<_EnrolStudentDialog> createState() => _EnrolStudentDialogState();
}

class _EnrolStudentDialogState extends State<_EnrolStudentDialog> {
  static const List<String> _demoUsers = <String>[
    'Admin User',
    'John Doe',
    'Jane Smith',
    'Ali Hassan',
  ];

  String? _selectedUser;
  String? _selectedCourse;

  InputDecoration _dropdownDecoration({
    required String label,
    bool required = false,
  }) {
    return InputDecoration(
      label: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(color: Color(0xFF5F6B79), fontSize: 15),
          children:
              required
                  ? const <InlineSpan>[
                    TextSpan(
                      text: '*',
                      style: TextStyle(color: Color(0xFFE74C3C)),
                    ),
                  ]
                  : const <InlineSpan>[],
        ),
      ),
      hintText: 'Search',
      hintStyle: const TextStyle(color: Color(0xFF9AA5B1), fontSize: 31),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFD5DBE5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFD5DBE5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFF7D8DFF)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  void _submit() {
    if (_selectedUser == null || _selectedCourse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select user and course first.')),
      );
      return;
    }
    widget.onSubmit(_selectedUser!, _selectedCourse!);
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double dialogWidth = math.min(screenSize.width - 24, 640);
    final double dialogHeight = math.min(screenSize.height - 24, 760);
    final List<String> courses =
        widget.courseTitles.isEmpty
            ? const <String>['Introduction to Flutter']
            : widget.courseTitles;

    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      child: SizedBox(
        width: dialogWidth,
        height: dialogHeight,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 8, 12),
              child: Row(
                children: <Widget>[
                  const Text(
                    'Enrol a student',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5F6B79),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF757575)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFD2D8E2)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      value: _selectedUser,
                      isExpanded: true,
                      decoration: _dropdownDecoration(
                        label: 'User',
                        required: true,
                      ),
                      items: _demoUsers
                          .map(
                            (String name) => DropdownMenuItem<String>(
                              value: name,
                              child: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (String? value) {
                        setState(() {
                          _selectedUser = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedCourse,
                      isExpanded: true,
                      decoration: _dropdownDecoration(
                        label: 'Course to enrol',
                        required: true,
                      ),
                      items: courses
                          .map(
                            (String course) => DropdownMenuItem<String>(
                              value: course,
                              child: Text(
                                course,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (String? value) {
                        setState(() {
                          _selectedCourse = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6574F7),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            elevation: 3,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'Enrol student',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFD2D8E2)),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
              child: Row(
                children: <Widget>[
                  const Spacer(),
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B7685),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'Close',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w500,
                          ),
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
    );
  }
}

class _QuickActionsPanel extends StatefulWidget {
  const _QuickActionsPanel({
    super.key,
    required this.onAddCourse,
    required this.onAddLesson,
    required this.onAddStudent,
    required this.onEnrolStudent,
  });

  final VoidCallback onAddCourse;
  final VoidCallback onAddLesson;
  final VoidCallback onAddStudent;
  final VoidCallback onEnrolStudent;

  @override
  State<_QuickActionsPanel> createState() => _QuickActionsPanelState();
}

class _QuickActionsPanelState extends State<_QuickActionsPanel> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = 0; // Highlight first button (Add course) by default
  }

  Widget _buildActionButton({
    required int index,
    required String label,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    final bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? iconColor.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                isSelected
                    ? iconColor.withValues(alpha: 0.45)
                    : const Color(0xFFE7EBF2),
          ),
        ),
        child: SizedBox(
          height: 84,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: isSelected ? 0.18 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Icon(icon, color: iconColor, size: 15)),
              ),
              const SizedBox(height: 2),
              SizedBox(
                width: 92,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.8,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? iconColor : const Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Quick actions',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF213044),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                if (constraints.maxWidth < 560) {
                  final double tileWidth = (constraints.maxWidth - 12) / 2;
                  final double tileHeight = (constraints.maxHeight - 12) / 2;
                  final double aspectRatio =
                      tileWidth / math.max(1, tileHeight);

                  return GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: aspectRatio,
                    children: <Widget>[
                      _buildActionButton(
                        index: 0,
                        label: 'Add course',
                        icon: Icons.shopping_cart_outlined,
                        iconColor: const Color(0xFF6E7CFB),
                        onTap: widget.onAddCourse,
                      ),
                      _buildActionButton(
                        index: 1,
                        label: 'Add lesson',
                        icon: Icons.play_circle_outline,
                        iconColor: const Color(0xFF10CFA0),
                        onTap: widget.onAddLesson,
                      ),
                      _buildActionButton(
                        index: 2,
                        label: 'Add student',
                        icon: Icons.person_add_outlined,
                        iconColor: const Color(0xFFF6A623),
                        onTap: widget.onAddStudent,
                      ),
                      _buildActionButton(
                        index: 3,
                        label: 'Enrol student',
                        icon: Icons.assignment_outlined,
                        iconColor: const Color(0xFFFF5D73),
                        onTap: widget.onEnrolStudent,
                      ),
                    ],
                  );
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 120,
                        child: _buildActionButton(
                          index: 0,
                          label: 'Add course',
                          icon: Icons.shopping_cart_outlined,
                          iconColor: const Color(0xFF6E7CFB),
                          onTap: widget.onAddCourse,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 120,
                        child: _buildActionButton(
                          index: 1,
                          label: 'Add lesson',
                          icon: Icons.play_circle_outline,
                          iconColor: const Color(0xFF10CFA0),
                          onTap: widget.onAddLesson,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 120,
                        child: _buildActionButton(
                          index: 2,
                          label: 'Add student',
                          icon: Icons.person_add_outlined,
                          iconColor: const Color(0xFFF6A623),
                          onTap: widget.onAddStudent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 120,
                        child: _buildActionButton(
                          index: 3,
                          label: 'Enrol student',
                          icon: Icons.assignment_outlined,
                          iconColor: const Color(0xFFFF5D73),
                          onTap: widget.onEnrolStudent,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

const Map<String, IconData> _sidebarItemsWithIcons = <String, IconData>{
  'Dashboard': Icons.dashboard_outlined,
  'Courses': Icons.shopping_bag_outlined,
  'Bootcamp': Icons.school_outlined,
  'Team training': Icons.groups_outlined,
  'Tutor booking': Icons.person_outlined,
  'Ebook': Icons.description_outlined,
  'Enrollments': Icons.apartment_outlined,
  'Report': Icons.assessment_outlined,
  'Affiliate': Icons.shopping_bag_outlined,
  'Users': Icons.people_outlined,
  'Offline payment': Icons.payment_outlined,
  'Message': Icons.mail_outlined,
  'Newsletter': Icons.mail_outline_outlined,
  'Contact': Icons.contacts_outlined,
  'Blog': Icons.article_outlined,
  'Customer support': Icons.help_outline,
  'Addons': Icons.access_time_outlined,
  'Themes': Icons.brush_outlined,
  'Settings': Icons.settings_outlined,
  'Manage profile': Icons.person_outline,
};
