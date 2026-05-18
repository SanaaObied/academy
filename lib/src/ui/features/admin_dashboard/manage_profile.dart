import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../../../platform/drive_picker.dart';
import '../../../state/academy_controller.dart';
import '../../theme/admin_dashboard_theme.dart';

class ManageProfileScreen extends StatelessWidget {
  const ManageProfileScreen({
    required this.controller,
    required this.user,
    required this.onDashboardTap,
    required this.onManageCoursesTap,
    super.key,
  });

  final AcademyController controller;
  final UserProfile? user;
  final VoidCallback onDashboardTap;
  final VoidCallback onManageCoursesTap;

  @override
  Widget build(BuildContext context) {
    return ManageProfileEditor(
      controller: controller,
      profile: user ?? controller.user,
    );
  }
}

class ManageProfileEditor extends StatefulWidget {
  const ManageProfileEditor({
    required this.controller,
    required this.profile,
    super.key,
  });

  final AcademyController controller;
  final UserProfile? profile;

  @override
  State<ManageProfileEditor> createState() => _ManageProfileEditorState();
}

class _ManageProfileEditorState extends State<ManageProfileEditor> {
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
    final List<String> nameParts = _splitName(profile?.name);

    _firstNameController = TextEditingController(text: nameParts.first);
    _lastNameController = TextEditingController(text: nameParts.last);
    _emailController = TextEditingController(
      text: profile?.email ?? 'admin@example.com',
    );
    _facebookController = TextEditingController(
      text: profile?.facebookLink ?? 'http://www.facebook.com/admin',
    );
    _twitterController = TextEditingController(
      text: profile?.twitterLink ?? 'http://www.twitter.com/mobins',
    );
    _linkedinController = TextEditingController(
      text: profile?.linkedinLink ?? 'http://www.linkedin.com/admin',
    );
    _titleController = TextEditingController(
      text: 'Adobe Certified Instructor & Adobe Certified Expert',
    );
    _skillsController = TextEditingController(
      text: 'Write your skill and click the enter button',
    );
    _biographyController = TextEditingController(
      text:
          profile?.biography ??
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

  Widget _sectionCard(BuildContext context, {required Widget child}) {
    final AdminDashboardTheme ds = context.adminDashTheme;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: ds.panelBorder),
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
    BuildContext context,
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ],
    );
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

  Future<void> _pickPhoto() async {
    final String? selected = await pickDriveFile(context);
    if (selected == null || !mounted) {
      return;
    }
    setState(() {
      _photoUrl = selected;
    });
  }

  Future<void> _updateProfile() async {
    try {
      await widget.controller.adminActions.updateProfile(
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
      await widget.controller.adminActions.updatePassword(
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

  Widget _basicInfoCard(BuildContext context, UserProfile? profile) {
    return _sectionCard(
      context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'BASIC INFO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool stackNames = constraints.maxWidth < 420;
                final Widget firstName = _field(
                  context,
                  'First name',
                  _firstNameController,
                );
                final Widget lastName = _field(
                  context,
                  'Last name',
                  _lastNameController,
                );
                if (stackNames) {
                  return Column(
                    children: <Widget>[
                      firstName,
                      const SizedBox(height: 12),
                      lastName,
                    ],
                  );
                }
                return Row(
                  children: <Widget>[
                    Expanded(child: firstName),
                    const SizedBox(width: 12),
                    Expanded(child: lastName),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            _field(context, 'Email', _emailController),
            const SizedBox(height: 12),
            _field(context, 'Facebook link', _facebookController),
            const SizedBox(height: 12),
            _field(context, 'Twitter link', _twitterController),
            const SizedBox(height: 12),
            _field(context, 'Linkedin link', _linkedinController),
            const SizedBox(height: 12),
            _field(context, 'A short title about yourself', _titleController),
            const SizedBox(height: 12),
            _field(context, 'Skills', _skillsController),
            const SizedBox(height: 12),
            Text(
              'Biography',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                color: Theme.of(context).colorScheme.surface,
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
            Text(
              'Photo (The image size should be any square image)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool stackPhotoControls = constraints.maxWidth < 520;
                final Widget preview = CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).colorScheme.primary,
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
                      color: Theme.of(context).colorScheme.surface,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: Text(
                      _photoUrl == null || _photoUrl!.isEmpty
                          ? 'Choose file'
                          : 'Selected image',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );

                final Widget browseButton = SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    onPressed: _pickPhoto,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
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
                  backgroundColor: Theme.of(context).colorScheme.primary,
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

  Widget _passwordCard(BuildContext context) {
    return _sectionCard(
      context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _field(context, 'Current password', _currentPasswordController),
            const SizedBox(height: 12),
            _field(context, 'New password', _newPasswordController),
            const SizedBox(height: 12),
            _field(context, 'Confirm new password', _confirmPasswordController),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: _updatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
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

  Widget _adminInfoCard(BuildContext context, UserProfile? profile) {
    return _sectionCard(
      context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'ADMIN INFO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).colorScheme.primary,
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
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile?.role ?? 'admin',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.08),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Email',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile?.email ?? 'admin@academy.com',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface,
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
                color: Theme.of(
                  context,
                ).colorScheme.tertiary.withValues(alpha: 0.10),
                border: Border.all(
                  color: Theme.of(context).colorScheme.tertiary,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Status',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Active Administrator',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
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
    final UserProfile? profile = widget.profile;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            height: 52,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: Theme.of(context).colorScheme.surface,
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.manage_accounts_outlined,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(width: 8),
                Text(
                  'Manage profile',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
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
                    _basicInfoCard(context, profile),
                    const SizedBox(height: 12),
                    _passwordCard(context),
                    const SizedBox(height: 12),
                    _adminInfoCard(context, profile),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(flex: 7, child: _basicInfoCard(context, profile)),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: <Widget>[
                        _passwordCard(context),
                        const SizedBox(height: 12),
                        _adminInfoCard(context, profile),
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
  }
}
