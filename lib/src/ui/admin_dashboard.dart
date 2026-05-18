import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'dart:developer' as developer;

import '../models/models.dart';
import '../state/academy_controller.dart';
import 'admin_sidebar_panel.dart';
import 'courses_list_screen.dart';
import 'features/admin_dashboard/admin_dialogs.dart';
import 'features/admin_dashboard/course_overview_card.dart';
import 'features/admin_dashboard/manage_profile.dart';
import 'features/admin_dashboard/revenue_chart_card.dart';
import 'features/admin_dashboard/stats_widgets.dart';
import 'features/admin_dashboard/withdrawal_card.dart';
import 'theme/admin_dashboard_theme.dart';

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
        // Courses list manages its own listening; don't rebuild the whole
        // dashboard when course-related state changes.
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
    final AdminDashboardTheme ds = context.adminDashTheme;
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
          height: 128,
          child: _QuickActionsPanel(
            onAddCourse: () async {
              // Open the Add Course dialog directly from dashboard
              await showAddCourseDialog(context, controller);
            },
            onAddLesson: () {
              _setSelected('Courses');
            },
            onAddStudent:
                () => showAddStudentDialog(
                  context,
                  onSubmit: (
                    String firstName,
                    String lastName,
                    String email,
                    String password,
                  ) async {
                    await controller.studentController.addStudent(
                      firstName: firstName,
                      lastName: lastName,
                      email: email,
                      password: password,
                    );
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Student added.')),
                    );
                  },
                ),
            onEnrolStudent:
                () => showEnrolStudentDialog(
                  context,
                  courseTitles:
                      controller.courses
                          .map((Course course) => course.title)
                          .toList(),
                  onSubmit: (String userName, String courseTitle) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Enrollment request for $userName in $courseTitle captured.',
                        ),
                      ),
                    );
                  },
                ),
          ),
        ),
        const SizedBox(height: 16),
        _Panel(
          height: 250,
          child: instrument(
            'RevenueChartCard',
            RevenueChartCard(
              title: 'ADMIN REVENUE THIS YEAR',
              accent: ds.primaryAccent,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _StatGrid(
          controller: controller,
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
                    CourseOverviewCard(
                      activeCourses: controller.courses.length,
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
                    WithdrawalCard(courses: controller.courses),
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
              CourseOverviewCard(
                activeCourses: controller.courses.length,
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
              WithdrawalCard(courses: controller.courses),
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
                foregroundColor:
                    Theme.of(
                      routeContext,
                    ).extension<AdminDashboardTheme>()!.appBarForeground,
                elevation: 0.5,
              ),
              body: SafeArea(
                child: ManageProfileScreen(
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
    final AcademyController controller = widget.controller;
    final bool isWide = MediaQuery.of(context).size.width > 900;
    final AdminDashboardTheme ds = context.adminDashTheme;

    return Scaffold(
      backgroundColor: ds.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Academy Admin'),
        backgroundColor: Colors.white,
        foregroundColor: ds.appBarForeground,
        elevation: 0.5,
        actions: <Widget>[
          IconButton(
            tooltip: 'Log out',
            onPressed: () {
              widget.controller.logout();
            },
            icon: const Icon(Icons.logout, size: 20),
          ),
          if (isWide) ...<Widget>[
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
        ],
      ),
      drawer:
          isWide
              ? null
              : Drawer(
                child: SafeArea(
                  child: _ControllerAwareSidebar(
                    controller: controller,
                    selectedMenuItem: _selectedMenuItem,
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
                        user: controller.user,
                      );
                    },
                  ),
                ),
              ),
      body: SafeArea(
        child: Row(
          children: <Widget>[
            Expanded(
              child: _buildSelectedPage(
                controller: controller,
                user: controller.user,
                isWide: isWide,
              ),
            ),
            if (isWide && _showRightMenu)
              _ControllerAwareSidebar(
                controller: controller,
                selectedMenuItem: _selectedMenuItem,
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
                    user: controller.user,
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
}

class _StatGrid extends StatefulWidget {
  const _StatGrid({
    required this.controller,
    required this.crossAxisCount,
    required this.childAspectRatio,
  });

  final AcademyController controller;
  final int crossAxisCount;
  final double childAspectRatio;

  @override
  State<_StatGrid> createState() => _StatGridState();
}

class _StatGridState extends State<_StatGrid> {
  late List<StatCardData> _stats;

  @override
  void initState() {
    super.initState();
    _stats = _buildStats();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant _StatGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _stats = _buildStats();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    final List<StatCardData> newStats = _buildStats();
    if (!_areStatsEqual(_stats, newStats)) {
      setState(() {
        _stats = newStats;
      });
    }
  }

  List<StatCardData> _buildStats() {
    final AcademyController c = widget.controller;
    return <StatCardData>[
      StatCardData(
        icon: Icons.menu_book_outlined,
        value: c.courses.length.toString(),
        label: 'Number courses',
      ),
      StatCardData(
        icon: Icons.play_circle_outline,
        value:
            c.courses
                .fold<int>(
                  0,
                  (int sum, Course course) => sum + course.lessons.length,
                )
                .toString(),
        label: 'Number of lessons',
      ),
      StatCardData(
        icon: Icons.how_to_reg_outlined,
        value: c.enrolledCount.toString(),
        label: 'Number of enrolment',
      ),
      StatCardData(
        icon: Icons.groups_outlined,
        value: math.max(9, c.enrolledCount + 3).toString(),
        label: 'Number of student',
      ),
    ];
  }

  bool _areStatsEqual(List<StatCardData> a, List<StatCardData> b) {
    if (a.length != b.length) {
      return false;
    }
    for (int i = 0; i < a.length; i++) {
      if (a[i].value != b[i].value || a[i].label != b[i].label) {
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: widget.crossAxisCount,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: widget.childAspectRatio,
      children: _stats
          .map<Widget>(
            (StatCardData data) => _Panel(child: StatCard(data: data)),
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
    final AdminDashboardTheme ds = context.adminDashTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ds.panelBorder),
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
            Icon(icon, size: 42, color: ds.primaryAccent),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: ds.titleText,
              ),
            ),
            const SizedBox(height: 6),
            Text(subtitle, style: TextStyle(fontSize: 14, color: ds.bodyText)),
          ],
        ),
      ),
    );
  }
}

class _ControllerAwareSidebar extends StatelessWidget {
  const _ControllerAwareSidebar({
    required this.controller,
    required this.selectedMenuItem,
    required this.onDashboardTap,
    required this.onManageCoursesTap,
    required this.onManageProfileTap,
    this.onClose,
  });

  final AcademyController controller;
  final String selectedMenuItem;
  final VoidCallback onDashboardTap;
  final VoidCallback onManageCoursesTap;
  final VoidCallback onManageProfileTap;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        return AdminSidebarPanel(
          user: controller.user,
          manageCoursesActive: selectedMenuItem == 'Courses',
          manageProfileActive: selectedMenuItem == 'Manage profile',
          onDashboardTap: onDashboardTap,
          onManageCoursesTap: onManageCoursesTap,
          onManageProfileTap: onManageProfileTap,
          onClose: onClose,
        );
      },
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
                        color: context.adminDashTheme.bodyText,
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
                  color: null,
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
                Text(
                  'Admin',
                  style: TextStyle(
                    fontSize: 10,
                    color: context.adminDashTheme.bodyText,
                  ),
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

  Widget _buildNavIcon(
    BuildContext context,
    IconData icon, {
    required bool active,
  }) {
    final AdminDashboardTheme ds = context.adminDashTheme;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: active ? ds.quickActionBackground : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 16,
        color: active ? ds.primaryAccent : ds.bodyText,
      ),
    );
  }

  Widget _buildNavTile({
    required BuildContext context,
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
          color:
              active
                  ? context.adminDashTheme.quickActionBackground
                  : Colors.transparent,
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
          leading: _buildNavIcon(context, icon, active: active),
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
                  context: context,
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

// MiniMetric and StatCardData moved to features/admin_dashboard/stats_widgets.dart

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
    final AdminDashboardTheme ds = context.adminDashTheme;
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
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? iconColor.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                isSelected
                    ? iconColor.withValues(alpha: 0.45)
                    : ds.quickActionBackground,
          ),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool tightHeight = constraints.maxHeight < 78;

            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: tightHeight ? 32 : 38,
                    height: tightHeight ? 32 : 38,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(
                        alpha: isSelected ? 0.18 : 0.1,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        color: iconColor,
                        size: tightHeight ? 15 : 17,
                      ),
                    ),
                  ),
                  if (isSelected && !tightHeight) ...<Widget>[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 100,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: iconColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AdminDashboardTheme ds = context.adminDashTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Quick actions',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ds.appBarForeground,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 120,
                    child: _buildActionButton(
                      index: 0,
                      label: 'Add course',
                      icon: Icons.shopping_cart_outlined,
                      iconColor: ds.primaryAccent,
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
                      iconColor: ds.successAccent,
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
                      iconColor: ds.warningAccent,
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
                      iconColor: ds.dangerAccent,
                      onTap: widget.onEnrolStudent,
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
