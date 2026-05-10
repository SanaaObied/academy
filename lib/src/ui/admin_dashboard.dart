import 'dart:math' as math;

import 'package:flutter/foundation.dart';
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
  bool _showRightMenu = false;
  bool _showLeftMenu = false;
  int _mobileTabIndex = 0;
  bool _showManageCourses = false;
  bool _showManageProfile = false;
  String _selectedMenuItem = 'Dashboard';

  String _getUserInitials(UserProfile? user) {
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

  Widget _buildMobileUserAvatar(UserProfile? user) {
    if (user?.photoUrl != null && user!.photoUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: 18,
        backgroundColor: Colors.white.withOpacity(0.12),
        child: ClipOval(
          child: Image.network(
            user.photoUrl!,
            width: 36,
            height: 36,
            fit: BoxFit.cover,
            errorBuilder: (
              BuildContext context,
              Object error,
              StackTrace? stackTrace,
            ) {
              return CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFF4B7FFF),
                child: Text(
                  _getUserInitials(user),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
        ),
      );
    } else {
      return CircleAvatar(
        radius: 18,
        backgroundColor: const Color(0xFF4B7FFF),
        child: Text(
          _getUserInitials(user),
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
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? child) {
        final AcademyController controller = widget.controller;
        final UserProfile? user = controller.user;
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

        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth >= 1100;
            final bool isMobileApp = constraints.maxWidth < 700;
            final bool forceMobileLayout =
                defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS;
            final bool showManageCourses = _showManageCourses;
            final bool showManageProfile = _showManageProfile;

            if (isMobileApp || forceMobileLayout) {
              return _buildMobileScaffold(
                context: context,
                user: user,
                stats: stats,
                totalCourses: totalCourses,
                controller: controller,
              );
            }

            return Scaffold(
              backgroundColor: const Color(0xFFF3F5F9),
              body: SafeArea(
                child: Row(
                  children: <Widget>[
                    if (isWide) ...<Widget>[
                      AdminSidebarPanel(
                        user: user,
                        manageCoursesActive: showManageCourses,
                        manageProfileActive: showManageProfile,
                        onDashboardTap: () {
                          setState(() {
                            _showManageCourses = false;
                            _showManageProfile = false;
                          });
                        },
                        onManageCoursesTap: () {
                          setState(() {
                            _showManageCourses = true;
                            _showManageProfile = false;
                          });
                        },
                        onManageProfileTap: () {
                          setState(() {
                            _showManageCourses = false;
                            _showManageProfile = true;
                          });
                        },
                      ),
                    ],
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                        child: Column(
                          children: <Widget>[
                            if (!showManageProfile) ...<Widget>[
                              _AdminTopBar(
                                user: user,
                                onLogoTap: () {},
                                onLogout: controller.logout,
                              ),
                              const SizedBox(height: 16),
                            ],
                            Expanded(
                              child:
                                  _selectedMenuItem == 'Manage profile'
                                      ? _ManageProfileScreen(
                                        controller: controller,
                                        user: user,
                                        onDashboardTap: () {
                                          setState(() {
                                            _selectedMenuItem = 'Dashboard';
                                            _showManageCourses = false;
                                            _showManageProfile = false;
                                          });
                                        },
                                        onManageCoursesTap: () {
                                          setState(() {
                                            _selectedMenuItem = 'Courses';
                                            _showManageCourses = true;
                                            _showManageProfile = false;
                                          });
                                        },
                                      )
                                      : _selectedMenuItem == 'Courses'
                                      ? CoursesListScreen(
                                        controller: controller,
                                        onDashboardTap: () {
                                          setState(() {
                                            _selectedMenuItem = 'Dashboard';
                                            _showManageCourses = false;
                                            _showManageProfile = false;
                                          });
                                        },
                                        onManageCoursesTap: () {
                                          setState(() {
                                            _selectedMenuItem = 'Courses';
                                            _showManageCourses = true;
                                            _showManageProfile = false;
                                          });
                                        },
                                      )
                                      : Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Expanded(
                                            child: ListView(
                                              children: <Widget>[
                                                _Panel(
                                                  height: 250,
                                                  child: instrument(
                                                    'RevenueChartCard',
                                                    _RevenueChartCard(
                                                      title:
                                                          'ADMIN REVENUE THIS YEAR',
                                                      accent: const Color(
                                                        0xFF6E7CFB,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                _Panel(
                                                  height: 120,
                                                  child: _QuickActionsPanel(),
                                                ),
                                                const SizedBox(height: 16),
                                                _buildStatGrid(
                                                  stats: stats,
                                                  crossAxisCount:
                                                      isWide ? 4 : 2,
                                                  childAspectRatio:
                                                      isWide ? 2.55 : 1.65,
                                                ),
                                                const SizedBox(height: 16),
                                                if (isWide)
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: <Widget>[
                                                      Expanded(
                                                        flex: 4,
                                                        child: _Panel(
                                                          height: 330,
                                                          child: instrument(
                                                            'CourseOverviewCard',
                                                            _CourseOverviewCard(
                                                              activeCourses:
                                                                  totalCourses,
                                                              pendingCourses: math.max(
                                                                0,
                                                                controller
                                                                        .bundles
                                                                        .length -
                                                                    4,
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
                                                            _WithdrawalCard(
                                                              courses:
                                                                  controller
                                                                      .courses,
                                                            ),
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
                                                        activeCourses:
                                                            totalCourses,
                                                        pendingCourses: math
                                                            .max(
                                                              0,
                                                              controller
                                                                      .bundles
                                                                      .length -
                                                                  4,
                                                            ),
                                                        compact: true,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),
                                                  _Panel(
                                                    height: 280,
                                                    child: instrument(
                                                      'WithdrawalCard',
                                                      _WithdrawalCard(
                                                        courses:
                                                            controller.courses,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          if (_showRightMenu &&
                                              isWide) ...<Widget>[
                                            const SizedBox(width: 16),
                                            _RightSidebarPanel(
                                              user: user,
                                              selectedMenuItem:
                                                  _selectedMenuItem,
                                              onMenuItemSelected: (
                                                String item,
                                              ) {
                                                setState(() {
                                                  _selectedMenuItem = item;
                                                  if (item == 'Dashboard') {
                                                    _showManageCourses = false;
                                                    _showManageProfile = false;
                                                  } else if (item ==
                                                      'Courses') {
                                                    _showManageCourses = true;
                                                    _showManageProfile = false;
                                                  } else if (item ==
                                                      'Manage profile') {
                                                    _showManageCourses = false;
                                                    _showManageProfile = true;
                                                  }
                                                });
                                                debugPrint(
                                                  '[HOME ADMIN] Selected: $item',
                                                );
                                              },
                                              onClose: () {
                                                setState(() {
                                                  _showRightMenu = false;
                                                });
                                              },
                                            ),
                                          ],
                                        ],
                                      ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMobileScaffold({
    required BuildContext context,
    required UserProfile? user,
    required List<_StatCardData> stats,
    required int totalCourses,
    required AcademyController controller,
  }) {
    return Scaffold(
      // Prevent the scaffold from resizing when the IME (keyboard) appears,
      // which avoids layout jumps that differ from web behavior on emulator.
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFF3F5F9),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: _RightSidebarPanel(
            user: user,
            selectedMenuItem: _selectedMenuItem,
            onMenuItemSelected: (String item) {
              setState(() {
                _selectedMenuItem = item;
                if (item == 'Dashboard') {
                  _showManageCourses = false;
                  _showManageProfile = false;
                } else if (item == 'Courses') {
                  _showManageCourses = true;
                  _showManageProfile = false;
                } else if (item == 'Manage profile') {
                  _showManageCourses = false;
                  _showManageProfile = true;
                }
              });
              debugPrint('[MOBILE] Selected: $item');

              // On mobile, open certain admin pages as full-screen routes
              if (item == 'Manage profile') {
                // close drawer first
                Navigator.of(context).maybePop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder:
                        (BuildContext navCtx) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Manage profile'),
                            backgroundColor: const Color(0xFF213044),
                          ),
                          body: _ManageProfileScreen(
                            controller: controller,
                            user: user,
                            onDashboardTap: () {
                              setState(() {
                                _selectedMenuItem = 'Dashboard';
                                _showManageCourses = false;
                                _showManageProfile = false;
                              });
                              Navigator.of(context).pop();
                            },
                            onManageCoursesTap: () {
                              setState(() {
                                _selectedMenuItem = 'Courses';
                                _showManageCourses = true;
                                _showManageProfile = false;
                              });
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                  ),
                );
              } else if (item == 'Courses') {
                Navigator.of(context).maybePop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder:
                        (BuildContext navCtx) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Courses'),
                            backgroundColor: const Color(0xFF213044),
                          ),
                          body: CoursesListScreen(
                            controller: controller,
                            onDashboardTap: () {
                              setState(() {
                                _selectedMenuItem = 'Dashboard';
                                _showManageCourses = false;
                                _showManageProfile = false;
                              });
                              Navigator.of(context).pop();
                            },
                            onManageCoursesTap: () {
                              setState(() {
                                _selectedMenuItem = 'Courses';
                                _showManageCourses = true;
                                _showManageProfile = false;
                              });
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                  ),
                );
              }
            },
            onClose: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF213044),
        elevation: 0,
        toolbarHeight: 78,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        foregroundColor: Colors.white,
        titleSpacing: 0,
        leading: Container(
          margin: const EdgeInsets.only(left: 12, top: 10, bottom: 10),
          child: Container(
            width: 40,
            height: 40,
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
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Academy Admin',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Text(
              user?.name ?? 'John Doe',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: <Widget>[
          // Menu icon to open the left drawer on mobile/emulator
          Container(
            margin: const EdgeInsets.only(right: 8, top: 10, bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24),
            ),
            child: Builder(
              builder: (BuildContext ctx) {
                return IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white, size: 20),
                  onPressed: () {
                    Scaffold.of(ctx).openDrawer();
                  },
                  tooltip: 'Menu',
                );
              },
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Account',
            onSelected: (String value) {
              if (value == 'logout') {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    controller.logout();
                  }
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
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _buildMobileUserAvatar(user),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _mobileTabIndex,
          children: <Widget>[
            _MobileDashboardPage(
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFFEEF2FF), Color(0xFFE0F2FE)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Welcome back, ${user?.name ?? 'John Doe'}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF213044),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Track revenue, requests, and course activity from one place.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5B6577),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _Panel(height: 160, child: _QuickActionsPanel()),
                const SizedBox(height: 16),
                _Panel(
                  height: 260,
                  child: instrument(
                    'RevenueChartCard',
                    _RevenueChartCard(
                      title: 'ADMIN REVENUE THIS YEAR',
                      accent: const Color(0xFF6E7CFB),
                      compact: true,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatGrid(
                  stats: stats,
                  crossAxisCount: 2,
                  childAspectRatio: 1.42,
                ),
                const SizedBox(height: 16),
                _Panel(
                  height: 300,
                  child: instrument(
                    'CourseOverviewCard',
                    _CourseOverviewCard(
                      activeCourses: totalCourses,
                      pendingCourses: math.max(
                        0,
                        controller.bundles.length - 4,
                      ),
                      compact: true,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _Panel(
                  height: 310,
                  child: _WithdrawalCard(
                    courses: controller.courses,
                    compact: true,
                  ),
                ),
              ],
            ),
            _MobileDashboardPage(
              children: <Widget>[
                _Panel(
                  height: 220,
                  child: _RevenueChartCard(
                    title: 'ADMIN REVENUE THIS YEAR',
                    accent: const Color(0xFF6E7CFB),
                    compact: true,
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatGrid(
                  stats: stats,
                  crossAxisCount: 2,
                  childAspectRatio: 1.35,
                ),
                const SizedBox(height: 16),
                _Panel(
                  height: 340,
                  child: _CourseOverviewCard(
                    activeCourses: totalCourses,
                    pendingCourses: math.max(0, controller.bundles.length - 4),
                    compact: true,
                  ),
                ),
              ],
            ),
            _MobileDashboardPage(
              children: <Widget>[
                _Panel(
                  height: 220,
                  child: _WithdrawalCard(
                    courses: controller.courses,
                    compact: true,
                  ),
                ),
                const SizedBox(height: 16),
                _Panel(
                  height: 240,
                  child: _CourseOverviewCard(
                    activeCourses: totalCourses,
                    pendingCourses: math.max(0, controller.bundles.length - 4),
                    compact: true,
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatGrid(
                  stats: stats,
                  crossAxisCount: 2,
                  childAspectRatio: 1.42,
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: _mobileTabIndex,
            height: 70,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (int index) {
              setState(() {
                _mobileTabIndex = index;
              });
            },
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Courses',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Requests',
              ),
            ],
          ),
        ),
      ),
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

/// Helper to instrument widget construction with a timeline event.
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

class _RightSidebarPanel extends StatelessWidget {
  const _RightSidebarPanel({
    required this.user,
    required this.selectedMenuItem,
    required this.onMenuItemSelected,
    this.onClose,
  });

  final UserProfile? user;
  final String selectedMenuItem;
  final ValueChanged<String> onMenuItemSelected;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.fromLTRB(0, 12, 12, 12),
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
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFFF4FAFF), Color(0xFFEAF0FF)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                CircleAvatar(
                  radius: 32,
                  backgroundColor: const Color(0xFF6A4EEB),
                  child: Text(
                    user?.name != null && user!.name!.isNotEmpty
                        ? user!.name!
                            .split(' ')
                            .map((String part) => part.characters.first)
                            .join()
                            .toUpperCase()
                        : 'JD',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.name ?? 'John Doe',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'NAVIGATION',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF718096),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: _sidebarItemsWithIcons.length,
              separatorBuilder:
                  (BuildContext context, int index) => const Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: 40,
                    endIndent: 20,
                    color: Color(0xFFE8ECF2),
                  ),
              itemBuilder: (BuildContext context, int index) {
                final String label = _sidebarItemsWithIcons.keys.elementAt(
                  index,
                );
                final IconData icon = _sidebarItemsWithIcons[label]!;
                final bool isLast = index == _sidebarItemsWithIcons.length - 1;
                final bool isSelected = selectedMenuItem == label;
                return _SidebarMenuItem(
                  label: label,
                  icon: icon,
                  isLast: isLast,
                  isSelected: isSelected,
                  onSelected: onMenuItemSelected,
                );
              },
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

  @override
  Widget build(BuildContext context) {
    final UserProfile? profile = user ?? controller.user;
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                flex: 7,
                child: _sectionCard(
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
                        Row(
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
                          initialValue:
                              'Write your skill and click the enter button',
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
                            Expanded(
                              child: Container(
                                height: 38,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: const Color(0xFFE1E7F0),
                                  ),
                                ),
                                child: const Text(
                                  'Choose file',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF516075),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 38,
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFFE1E7F0),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                child: const Text('Browse'),
                              ),
                            ),
                          ],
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
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 5,
                child: Column(
                  children: <Widget>[
                    _sectionCard(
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
                    ),
                    const SizedBox(height: 12),
                    _sectionCard(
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
                                        .split(RegExp(r'\s+'))
                                        .map(
                                          (String part) =>
                                              part.isNotEmpty ? part[0] : '',
                                        )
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                border: Border.all(
                                  color: const Color(0xFF6A4EEB),
                                  width: 1,
                                ),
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
                                border: Border.all(
                                  color: const Color(0xFFD4A574),
                                  width: 1,
                                ),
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
                    ),
                    const SizedBox(height: 12),
                    const SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          ),
        ],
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

class _QuickActionsPanel extends StatelessWidget {
  const _QuickActionsPanel({super.key});

  Widget _buildActionButton(String label, IconData icon, Color iconColor) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          // TODO: Add action handlers
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Icon(icon, color: iconColor, size: 24)),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF5B6577),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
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
            child: Row(
              children: <Widget>[
                _buildActionButton(
                  'Add course',
                  Icons.shopping_cart_outlined,
                  const Color(0xFF6E7CFB),
                ),
                const SizedBox(width: 12),
                _buildActionButton(
                  'Add lesson',
                  Icons.play_circle_outline,
                  const Color(0xFF10CFA0),
                ),
                const SizedBox(width: 12),
                _buildActionButton(
                  'Add student',
                  Icons.person_add_outlined,
                  const Color(0xFFF6A623),
                ),
                const SizedBox(width: 12),
                _buildActionButton(
                  'Enrol student',
                  Icons.assignment_outlined,
                  const Color(0xFFFF5D73),
                ),
              ],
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
