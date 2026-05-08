import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';

class AdminSidebarPanel extends StatelessWidget {
  const AdminSidebarPanel({
    super.key,
    required this.user,
    required this.manageCoursesActive,
    required this.manageProfileActive,
    required this.onDashboardTap,
    required this.onManageCoursesTap,
    required this.onManageProfileTap,
    this.onClose,
    this.compactMode = false,
  });

  final UserProfile? user;
  final bool manageCoursesActive;
  final bool manageProfileActive;
  final VoidCallback onDashboardTap;
  final VoidCallback onManageCoursesTap;
  final VoidCallback onManageProfileTap;
  final VoidCallback? onClose;
  final bool compactMode;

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
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEFF3FF) : const Color(0xFFF3F6FB),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        icon,
        size: 18,
        color: active ? const Color(0xFF5E6FF4) : const Color(0xFF64748B),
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
          color: active ? const Color(0xFFEFF3FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          dense: true,
          minLeadingWidth: 40,
          horizontalTitleGap: 12,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 2,
          ),
          leading: _buildNavIcon(icon, active: active),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 14,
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
                  size: 20,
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

  Widget _buildSectionHeader({
    required String label,
    required IconData icon,
    required bool active,
    required bool expanded,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Container(
        decoration: BoxDecoration(
          color:
              active || expanded ? const Color(0xFFEFF3FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          dense: true,
          minLeadingWidth: 40,
          horizontalTitleGap: 12,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 2,
          ),
          leading: _buildNavIcon(icon, active: active),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight:
                  active || expanded ? FontWeight.w700 : FontWeight.w500,
              color:
                  active || expanded
                      ? const Color(0xFF5E6FF4)
                      : const Color(0xFF516075),
            ),
          ),
          trailing: Icon(
            expanded
                ? Icons.keyboard_arrow_down_rounded
                : Icons.keyboard_arrow_right_rounded,
            size: 20,
            color: const Color(0xFFB1BAC8),
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildSubItem(
    String label, {
    bool active = false,
    bool indent = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: indent ? 54 : 40, right: 12, bottom: 2),
      child: Container(
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF4F7FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          dense: true,
          minLeadingWidth: 0,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 0,
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 13.2,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? const Color(0xFF5E6FF4) : const Color(0xFF516075),
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 160,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFF5FAFF), Color(0xFFFDFEFF)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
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
                    const Color(0xFFB9D6FF).withValues(alpha: 0.18),
                    const Color(0xFF83B4FF).withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -2,
            left: 16,
            child: Container(
              width: 168,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: <Color>[
                    const Color(0xFFAED0FF).withValues(alpha: 0.12),
                    const Color(0xFFEAF3FF).withValues(alpha: 0.08),
                  ],
                ),
              ),
            ),
          ),
          if (compactMode && onClose != null)
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(
                  Icons.close,
                  size: 18,
                  color: Color(0xFF98A5B7),
                ),
                onPressed: onClose,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const SizedBox(height: 6),
                CircleAvatar(
                  radius: 19,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFF3767F6),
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
                const SizedBox(height: 9),
                Text(
                  user?.name ?? 'John Doe',
                  style: const TextStyle(
                    fontSize: 13.5,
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
    final double width =
        compactMode
            ? math.min(336.0, MediaQuery.sizeOf(context).width * 0.88)
            : 284;
    final double height = MediaQuery.sizeOf(context).height;

    return SizedBox(
      width: width,
      height: height,
      child: Container(
        margin: EdgeInsets.fromLTRB(compactMode ? 0 : 12, 12, 0, 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFDFEFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE7EDF7)),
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
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                'NAVIGATION',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFF7D8AA0),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  _buildNavTile(
                    label: 'Dashboard',
                    icon: Icons.grid_view_rounded,
                    active: !manageCoursesActive,
                    onTap: onDashboardTap,
                  ),
                  _buildSectionHeader(
                    label: 'Courses',
                    icon: Icons.inbox_outlined,
                    active: manageCoursesActive,
                    expanded: true,
                    onTap: onManageCoursesTap,
                  ),
                  _buildSubItem(
                    'Manage courses',
                    active: manageCoursesActive,
                    onTap: onManageCoursesTap,
                  ),
                  _buildSubItem('Add new course'),
                  _buildSubItem('Course category'),
                  _buildSubItem('Coupons'),
                  _buildNavTile(
                    label: 'Course bundle',
                    icon: Icons.inbox_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Bootcamp',
                    icon: Icons.group_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Team training',
                    icon: Icons.view_list_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Tutor booking',
                    icon: Icons.event_note_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Ebook',
                    icon: Icons.menu_book_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Enrollments',
                    icon: Icons.hub_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Report',
                    icon: Icons.inventory_2_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Affiliate',
                    icon: Icons.bolt_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Users',
                    icon: Icons.people_outline,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Offline payment',
                    icon: Icons.payments_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Message',
                    icon: Icons.chat_bubble_outline,
                    active: false,
                  ),
                  _buildNavTile(
                    label: 'Newsletter',
                    icon: Icons.mail_outline,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Contact',
                    icon: Icons.contacts_outlined,
                    active: false,
                    showBadge: true,
                  ),
                  _buildNavTile(
                    label: 'Blog',
                    icon: Icons.article_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Customer support',
                    icon: Icons.support_agent_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  _buildNavTile(
                    label: 'Addons',
                    icon: Icons.add_circle_outline,
                    active: false,
                  ),
                  _buildNavTile(
                    label: 'Themes',
                    icon: Icons.brush_outlined,
                    active: false,
                  ),
                  _buildNavTile(
                    label: 'Settings',
                    icon: Icons.tune_outlined,
                    active: false,
                    showChevron: true,
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            manageProfileActive
                                ? const Color(0xFFEFF3FF)
                                : const Color(0xFFF6F8FC),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        dense: true,
                        minLeadingWidth: 36,
                        horizontalTitleGap: 12,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 2,
                        ),
                        leading: Icon(
                          Icons.person_outline,
                          size: 18,
                          color:
                              manageProfileActive
                                  ? const Color(0xFF5E6FF4)
                                  : const Color(0xFF6C7483),
                        ),
                        title: Text(
                          'Manage profile',
                          style: TextStyle(
                            fontSize: 13.2,
                            fontWeight: FontWeight.w600,
                            color:
                                manageProfileActive
                                    ? const Color(0xFF5E6FF4)
                                    : const Color(0xFF516075),
                          ),
                        ),
                        onTap: onManageProfileTap,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
