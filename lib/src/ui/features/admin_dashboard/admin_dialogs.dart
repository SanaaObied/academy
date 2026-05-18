import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../theme/admin_dashboard_theme.dart';

// Dialogs extracted from admin dashboard for reuse

Future<void> showAddStudentDialog(
  BuildContext context, {
  required void Function(String, String, String, String) onSubmit,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder:
        (BuildContext dialogContext) => AddStudentDialog(onSubmit: onSubmit),
  );
}

Future<void> showEnrolStudentDialog(
  BuildContext context, {
  required List<String> courseTitles,
  required void Function(String, String) onSubmit,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder:
        (BuildContext dialogContext) =>
            EnrolStudentDialog(courseTitles: courseTitles, onSubmit: onSubmit),
  );
}

class AddStudentDialog extends StatefulWidget {
  const AddStudentDialog({required this.onSubmit});

  final void Function(
    String firstName,
    String lastName,
    String email,
    String password,
  )
  onSubmit;

  @override
  State<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<AddStudentDialog> {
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
    Navigator.of(context).pop();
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
          style: TextStyle(
            color: Theme.of(context).extension<AdminDashboardTheme>()!.bodyText,
            fontSize: 15,
          ),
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
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(
          color:
              Theme.of(context).extension<AdminDashboardTheme>()!.primaryAccent,
        ),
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
                  Text(
                    'Add student',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color:
                          Theme.of(
                            context,
                          ).extension<AdminDashboardTheme>()!.titleText,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color:
                          Theme.of(
                            context,
                          ).extension<AdminDashboardTheme>()!.mutedText,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color:
                  Theme.of(
                    context,
                  ).extension<AdminDashboardTheme>()!.panelBorder,
            ),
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
                          fillColor:
                              Theme.of(context).colorScheme.surfaceVariant,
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
                          fillColor:
                              Theme.of(context).colorScheme.surfaceVariant,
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
                              backgroundColor:
                                  Theme.of(context)
                                      .extension<AdminDashboardTheme>()!
                                      .primaryAccent,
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
                        backgroundColor:
                            Theme.of(context).colorScheme.surfaceVariant,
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

class EnrolStudentDialog extends StatefulWidget {
  const EnrolStudentDialog({
    required this.courseTitles,
    required this.onSubmit,
  });

  final List<String> courseTitles;
  final void Function(String userName, String courseTitle) onSubmit;

  @override
  State<EnrolStudentDialog> createState() => _EnrolStudentDialogState();
}

class _EnrolStudentDialogState extends State<EnrolStudentDialog> {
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
          style: TextStyle(
            color: Theme.of(context).extension<AdminDashboardTheme>()!.bodyText,
            fontSize: 15,
          ),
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
      hintStyle: TextStyle(
        color: Theme.of(context).extension<AdminDashboardTheme>()!.mutedText,
        fontSize: 31,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(
          color:
              Theme.of(context).extension<AdminDashboardTheme>()!.primaryAccent,
        ),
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
    Navigator.of(context).pop();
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
                  Text(
                    'Enrol a student',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color:
                          Theme.of(
                            context,
                          ).extension<AdminDashboardTheme>()!.titleText,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color:
                          Theme.of(
                            context,
                          ).extension<AdminDashboardTheme>()!.mutedText,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color:
                  Theme.of(
                    context,
                  ).extension<AdminDashboardTheme>()!.panelBorder,
            ),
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
                            backgroundColor:
                                Theme.of(context)
                                    .extension<AdminDashboardTheme>()!
                                    .primaryAccent,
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
                        backgroundColor:
                            Theme.of(context).colorScheme.surfaceVariant,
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
