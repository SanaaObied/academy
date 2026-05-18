import 'package:flutter/material.dart';
import '../../theme/admin_dashboard_theme.dart';

class RevenueChartCard extends StatelessWidget {
  const RevenueChartCard({
    required this.title,
    required this.accent,
    this.compact = false,
    Key? key,
  }) : super(key: key);

  final String title;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AdminDashboardTheme ds = context.adminDashTheme;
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
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ds.titleText,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CustomPaint(
              painter: _RevenueChartPainter(
                accent: accent,
                labelColor: ds.mutedText,
                compact: compact,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueChartPainter extends CustomPainter {
  _RevenueChartPainter({
    required this.accent,
    required this.labelColor,
    this.compact = false,
  });

  final Color accent;
  final Color labelColor;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    const Color gridColor = Color(0xFFEDEFF4);
    final Paint gridPaint =
        Paint()
          ..color = gridColor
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
            colors: <Color>[accent.withOpacity(0.38), accent.withOpacity(0.02)],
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
        style: TextStyle(fontSize: compact ? 7 : 8, color: labelColor),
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
    return oldDelegate.accent != accent ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.compact != compact;
  }
}
