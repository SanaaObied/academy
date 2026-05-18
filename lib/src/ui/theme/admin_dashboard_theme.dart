import 'package:flutter/material.dart';

@immutable
class AdminDashboardTheme extends ThemeExtension<AdminDashboardTheme> {
  const AdminDashboardTheme({
    required this.primaryAccent,
    required this.successAccent,
    required this.warningAccent,
    required this.dangerAccent,
    required this.appBarForeground,
    required this.scaffoldBackground,
    required this.panelBorder,
    required this.titleText,
    required this.bodyText,
    required this.mutedText,
    required this.quickActionBackground,
  });

  final Color primaryAccent;
  final Color successAccent;
  final Color warningAccent;
  final Color dangerAccent;
  final Color appBarForeground;
  final Color scaffoldBackground;
  final Color panelBorder;
  final Color titleText;
  final Color bodyText;
  final Color mutedText;
  final Color quickActionBackground;

  static const AdminDashboardTheme light = AdminDashboardTheme(
    primaryAccent: Color(0xFF6E7CFB),
    successAccent: Color(0xFF10CFA0),
    warningAccent: Color(0xFFF6A623),
    dangerAccent: Color(0xFFFF5D73),
    appBarForeground: Color(0xFF213044),
    scaffoldBackground: Color(0xFFF3F5F9),
    panelBorder: Color(0xFFE6EBF2),
    titleText: Color(0xFF1E2A3A),
    bodyText: Color(0xFF5B6577),
    mutedText: Color(0xFF8892A6),
    quickActionBackground: Color(0xFFE7EBF2),
  );

  static const AdminDashboardTheme dark = AdminDashboardTheme(
    primaryAccent: Color(0xFF9AA6FF),
    successAccent: Color(0xFF3BD8B2),
    warningAccent: Color(0xFFFFC266),
    dangerAccent: Color(0xFFFF8798),
    appBarForeground: Color(0xFFE2E8F0),
    scaffoldBackground: Color(0xFF0F172A),
    panelBorder: Color(0xFF334155),
    titleText: Color(0xFFF8FAFC),
    bodyText: Color(0xFFCBD5E1),
    mutedText: Color(0xFF94A3B8),
    quickActionBackground: Color(0xFF334155),
  );

  factory AdminDashboardTheme.fromColorScheme(ColorScheme scheme) {
    final bool isDark = scheme.brightness == Brightness.dark;
    return AdminDashboardTheme(
      primaryAccent: scheme.primary,
      successAccent: scheme.secondary,
      warningAccent: scheme.tertiary,
      dangerAccent: scheme.error,
      appBarForeground: scheme.onSurface,
      scaffoldBackground: scheme.surface,
      panelBorder: scheme.outlineVariant,
      titleText: scheme.onSurface,
      bodyText: scheme.onSurfaceVariant,
      mutedText: scheme.onSurfaceVariant,
      quickActionBackground:
          isDark
              ? scheme.surfaceContainerHighest
              : scheme.surfaceContainerHighest,
    );
  }

  @override
  AdminDashboardTheme copyWith({
    Color? primaryAccent,
    Color? successAccent,
    Color? warningAccent,
    Color? dangerAccent,
    Color? appBarForeground,
    Color? scaffoldBackground,
    Color? panelBorder,
    Color? titleText,
    Color? bodyText,
    Color? mutedText,
    Color? quickActionBackground,
  }) {
    return AdminDashboardTheme(
      primaryAccent: primaryAccent ?? this.primaryAccent,
      successAccent: successAccent ?? this.successAccent,
      warningAccent: warningAccent ?? this.warningAccent,
      dangerAccent: dangerAccent ?? this.dangerAccent,
      appBarForeground: appBarForeground ?? this.appBarForeground,
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      panelBorder: panelBorder ?? this.panelBorder,
      titleText: titleText ?? this.titleText,
      bodyText: bodyText ?? this.bodyText,
      mutedText: mutedText ?? this.mutedText,
      quickActionBackground:
          quickActionBackground ?? this.quickActionBackground,
    );
  }

  @override
  AdminDashboardTheme lerp(
    covariant ThemeExtension<AdminDashboardTheme>? other,
    double t,
  ) {
    if (other is! AdminDashboardTheme) {
      return this;
    }
    return AdminDashboardTheme(
      primaryAccent: Color.lerp(primaryAccent, other.primaryAccent, t)!,
      successAccent: Color.lerp(successAccent, other.successAccent, t)!,
      warningAccent: Color.lerp(warningAccent, other.warningAccent, t)!,
      dangerAccent: Color.lerp(dangerAccent, other.dangerAccent, t)!,
      appBarForeground:
          Color.lerp(appBarForeground, other.appBarForeground, t)!,
      scaffoldBackground:
          Color.lerp(scaffoldBackground, other.scaffoldBackground, t)!,
      panelBorder: Color.lerp(panelBorder, other.panelBorder, t)!,
      titleText: Color.lerp(titleText, other.titleText, t)!,
      bodyText: Color.lerp(bodyText, other.bodyText, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      quickActionBackground:
          Color.lerp(quickActionBackground, other.quickActionBackground, t)!,
    );
  }
}

extension AdminDashboardThemeX on BuildContext {
  AdminDashboardTheme get adminDashTheme =>
      Theme.of(this).extension<AdminDashboardTheme>() ??
      AdminDashboardTheme.light;
}
