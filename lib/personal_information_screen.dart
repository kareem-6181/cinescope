import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'storage_service.dart';
import 'app_theme.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState
    extends State<PersonalInformationScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();

  String profileImage = '';
  bool isEditing = false;

  @override
  void initState() {
    super.initState();

    final name = StorageService.getUserName().split(' ');

    firstNameController.text = StorageService.getFirstName().isNotEmpty
        ? StorageService.getFirstName()
        : name.first;

    lastNameController.text = StorageService.getLastName().isNotEmpty
        ? StorageService.getLastName()
        : name.length > 1
            ? name.sublist(1).join(' ')
            : '';

    emailController.text = StorageService.getUserEmail();
    profileImage = StorageService.getProfileImage();
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  void cancelEditing() {
    final name = StorageService.getUserName().split(' ');

    firstNameController.text = StorageService.getFirstName().isNotEmpty
        ? StorageService.getFirstName()
        : name.first;

    lastNameController.text = StorageService.getLastName().isNotEmpty
        ? StorageService.getLastName()
        : name.length > 1
            ? name.sublist(1).join(' ')
            : '';

    setState(() {
      isEditing = false;
    });
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 75,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      setState(() {
        profileImage = base64Encode(bytes);
      });

      await StorageService.saveProfileImage(profileImage);
    }
  }

  Future<void> saveInformation() async {
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your first and last name'),
        ),
      );
      return;
    }

    final updated = await StorageService.updateUserName(
      email: emailController.text,
      firstName: firstName,
      lastName: lastName,
    );

    if (!mounted) return;

    if (!updated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update account information'),
        ),
      );
      return;
    }

    setState(() {
      isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Personal information updated successfully'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final surfaceColor = Theme.of(context).colorScheme.surface;

    final fullName =
        '${firstNameController.text} ${lastNameController.text}'.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Personal Information',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.primaryColor,
                  width: 3,
                ),
              ),
              child: CircleAvatar(
                radius: 65,
                backgroundColor: surfaceColor,
                backgroundImage: profileImage.isNotEmpty
                    ? MemoryImage(base64Decode(profileImage))
                    : null,
                child: profileImage.isEmpty
                    ? Icon(
                        Icons.person_rounded,
                        size: 65,
                        color: textColor.withValues(alpha: 0.4),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 15),
            TextButton.icon(
              onPressed: pickImage,
              icon: const Icon(
                Icons.camera_alt_rounded,
                color: AppTheme.primaryColor,
              ),
              label: const Text(
                'Change Profile Photo',
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              fullName.isEmpty ? 'Movie Lover' : fullName,
              style: TextStyle(
                color: textColor,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              emailController.text,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.55),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 35),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Account Details',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    if (isEditing) {
                      cancelEditing();
                    } else {
                      setState(() {
                        isEditing = true;
                      });
                    }
                  },
                  icon: Icon(
                    isEditing ? Icons.close : Icons.edit_rounded,
                    size: 17,
                  ),
                  label: Text(isEditing ? 'Cancel' : 'Edit'),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _buildField(
              title: 'First Name',
              controller: firstNameController,
              icon: Icons.person_outline_rounded,
              enabled: isEditing,
            ),
            const SizedBox(height: 16),
            _buildField(
              title: 'Last Name',
              controller: lastNameController,
              icon: Icons.person_outline_rounded,
              enabled: isEditing,
            ),
            const SizedBox(height: 16),
            _buildField(
              title: 'Email Address',
              controller: emailController,
              icon: Icons.email_outlined,
              enabled: false,
              keyboardType: TextInputType.emailAddress,
            ),
            if (isEditing) ...[
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: saveInformation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String title,
    required TextEditingController controller,
    required IconData icon,
    required bool enabled,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          enabled: enabled,
          readOnly: !enabled,
          keyboardType: keyboardType,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: AppTheme.primaryColor,
              size: 21,
            ),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: AppTheme.primaryColor.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}