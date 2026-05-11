import 'package:flutter/material.dart';

import '../platform/drive_picker.dart';
import '../state/academy_controller.dart';

class StudentEditProfileScreen extends StatefulWidget {
  const StudentEditProfileScreen({super.key, required this.controller});

  final AcademyController controller;

  @override
  State<StudentEditProfileScreen> createState() =>
      _StudentEditProfileScreenState();
}

class _StudentEditProfileScreenState extends State<StudentEditProfileScreen> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _biographyController;
  late final TextEditingController _facebookController;
  late final TextEditingController _twitterController;
  late final TextEditingController _linkedinController;

  String? _photoUrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final String fullName = widget.controller.user?.name.trim() ?? 'Student';
    final List<String> nameParts = fullName.split(RegExp(r'\s+'));
    final String firstName = nameParts.isNotEmpty ? nameParts.first : 'Student';
    final String lastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'Demo';

    _firstNameController = TextEditingController(text: firstName);
    _lastNameController = TextEditingController(text: lastName);
    _biographyController = TextEditingController(
      text:
          widget.controller.user?.biography ??
          'Sharing is who I am, and teaching is where I am at my best.',
    );
    _facebookController = TextEditingController(
      text: widget.controller.user?.facebookLink ?? '',
    );
    _twitterController = TextEditingController(
      text: widget.controller.user?.twitterLink ?? '',
    );
    _linkedinController = TextEditingController(
      text: widget.controller.user?.linkedinLink ?? '',
    );
    _photoUrl = widget.controller.user?.photoUrl;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _biographyController.dispose();
    _facebookController.dispose();
    _twitterController.dispose();
    _linkedinController.dispose();
    super.dispose();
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

  Future<void> _saveProfile() async {
    setState(() {
      _isSaving = true;
    });

    try {
      await widget.controller.updateStudentProfile(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        biography: _biographyController.text,
        facebookLink: _facebookController.text,
        twitterLink: _twitterController.text,
        linkedinLink: _linkedinController.text,
        photoUrl: _photoUrl ?? '',
      );

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
      Navigator.of(context).maybePop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
  }) {
    final bool isMultiline = maxLines > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Color(0xFF111111),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          constraints: BoxConstraints(minHeight: isMultiline ? 138 : 60),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            minLines: isMultiline ? 5 : 1,
            textAlignVertical:
                isMultiline ? TextAlignVertical.top : TextAlignVertical.center,
            decoration: InputDecoration(
              hintText: label,
              hintStyle: const TextStyle(color: Color(0xFFC9CBD2)),
              prefixIcon: Icon(icon, color: const Color(0xFFC5C7CE), size: 22),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 52,
                minHeight: 52,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 18,
                vertical: isMultiline ? 18 : 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String displayName =
        <String>[
          _firstNameController.text.trim(),
          _lastNameController.text.trim(),
        ].where((String value) => value.isNotEmpty).join(' ').trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF8F8F8F)),
        ),
        title: Row(
          children: <Widget>[
            const SizedBox(
              width: 28,
              height: 28,
              child: Image(
                image: AssetImage('assets/logo.png'),
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'academy',
              style: TextStyle(
                color: Color(0xFF1F1F2E),
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
        children: <Widget>[
          const Text(
            'Update Profile Picture',
            style: TextStyle(
              fontSize: 25,
              height: 1.05,
              fontWeight: FontWeight.w400,
              color: Color(0xFF111111),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                CircleAvatar(
                  radius: 54,
                  backgroundColor: const Color(0xFFE2E5EA),
                  backgroundImage: _profileImageProvider(_photoUrl),
                  child:
                      _photoUrl == null || _photoUrl!.isEmpty
                          ? const Icon(
                            Icons.person,
                            size: 50,
                            color: Color(0xFFB5B9C3),
                          )
                          : null,
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: GestureDetector(
                    onTap: _pickPhoto,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withAlpha(18),
                            blurRadius: 9,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: CircleAvatar(
                          radius: 19,
                          backgroundColor: Color(0xFF6D4BF5),
                          child: Icon(
                            Icons.photo_camera_outlined,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              displayName.isEmpty ? 'Student Demo' : displayName,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w500,
                color: Color(0xFF233043),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _field(
            label: 'First Name',
            controller: _firstNameController,
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 10),
          _field(
            label: 'Last Name',
            controller: _lastNameController,
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 10),
          _field(
            label: 'Biography',
            controller: _biographyController,
            icon: Icons.edit_outlined,
            maxLines: 5,
          ),
          const SizedBox(height: 10),
          _field(
            label: 'Facebook Link',
            controller: _facebookController,
            icon: Icons.facebook,
          ),
          const SizedBox(height: 10),
          _field(
            label: 'Twitter Link',
            controller: _twitterController,
            icon: Icons.flutter_dash,
          ),
          const SizedBox(height: 10),
          _field(
            label: 'LinkedIn Link',
            controller: _linkedinController,
            icon: Icons.work_outline,
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6F4AF6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child:
                  _isSaving
                      ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : const Text(
                        'Update Now',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
