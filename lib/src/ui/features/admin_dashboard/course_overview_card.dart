import 'package:flutter/material.dart';
import '../../theme/admin_dashboard_theme.dart';

class CourseOverviewCard extends StatelessWidget {
  const CourseOverviewCard({
    required this.activeCourses,
    required this.pendingCourses,
    this.compact = false,
  });

  final int activeCourses;
  final int pendingCourses;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AdminDashboardTheme ds = context.adminDashTheme;
    final double progress =
        activeCourses == 0
            ? 0
            : activeCourses / (activeCourses + pendingCourses + 1);
    return Padding(
      padding: EdgeInsets.all(compact ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'COURSE OVERVIEW',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ds.titleText,
            ),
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
                        valueColor: AlwaysStoppedAnimation<Color>(
                          ds.successAccent,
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
                        Text(
                          'Active courses',
                          style: TextStyle(fontSize: 11, color: ds.mutedText),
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
              MiniMetric(
                icon: Icons.trending_up,
                value: activeCourses.toString(),
                label: 'Active courses',
                color: ds.successAccent,
              ),
              MiniMetric(
                icon: Icons.trending_down,
                value: pendingCourses.toString(),
                label: 'Pending courses',
                color: ds.warningAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MiniMetric extends StatelessWidget {
  const MiniMetric({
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
    final AdminDashboardTheme ds = context.adminDashTheme;
    return Column(
      children: <Widget>[
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: ds.mutedText)),
      ],
    );
  }
}
