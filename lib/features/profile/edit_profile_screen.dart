import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/student_avatar.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _fullNameController;
  late TextEditingController _universityController;
  late TextEditingController _departmentController;
  late TextEditingController _semesterController;
  late TextEditingController _bioController;
  late TextEditingController _locationController;

  String _availability = 'Flexible';
  String _learningMethod = 'Both';
  XFile? _selectedImageFile;
  Uint8List? _selectedImageBytes;
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = ref.read(currentUserProvider).value;
      _fullNameController = TextEditingController(text: user?.fullName ?? '');
      _universityController = TextEditingController(
        text: user?.university ?? '',
      );
      _departmentController = TextEditingController(
        text: user?.department ?? '',
      );
      _semesterController = TextEditingController(text: user?.semester ?? '');
      _bioController = TextEditingController(text: user?.bio ?? '');
      _locationController = TextEditingController(text: user?.location ?? '');
      _availability = user?.availability ?? 'Flexible';
      _learningMethod = user?.preferredLearningMethod ?? 'Both';
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _universityController.dispose();
    _departmentController.dispose();
    _semesterController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final storageService = ref.read(storageServiceProvider);
    final file = await storageService.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        _selectedImageFile = file;
        _selectedImageBytes = bytes;
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUser = ref.read(currentUserProvider).value;
    if (currentUser == null) return;

    setState(() => _isLoading = true);

    try {
      String? imageUrl = currentUser.profileImage;

      // Upload image if newly selected
      if (_selectedImageFile != null) {
        final storageService = ref.read(storageServiceProvider);
        imageUrl = await storageService.uploadProfileImage(
          userId: currentUser.uid,
          imageFile: _selectedImageFile!,
        );
      }

      final updatedUser = currentUser.copyWith(
        fullName: _fullNameController.text.trim(),
        university: _universityController.text.trim(),
        department: _departmentController.text.trim(),
        semester: _semesterController.text.trim(),
        bio: _bioController.text.trim(),
        location: _locationController.text.trim(),
        availability: _availability,
        preferredLearningMethod: _learningMethod,
        profileImage: imageUrl,
        updatedAt: DateTime.now(),
      );

      try {
        await ref
            .read(userRepositoryProvider)
            .updateUser(updatedUser)
            .timeout(const Duration(seconds: 30));
      } on TimeoutException {
        throw TimeoutException(
          'The photo uploaded, but saving the profile to Firestore timed out.',
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image Picker
                Center(
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(48),
                        child: _selectedImageBytes != null
                            ? Image.memory(
                                _selectedImageBytes!,
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                              )
                            : StudentAvatar(
                                imageUrl: user?.profileImage,
                                name: user?.fullName ?? 'Student',
                                radius: 48,
                              ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: _pickImage,
                    child: const Text('Change Profile Picture'),
                  ),
                ),
                const SizedBox(height: 16),

                // Full Name
                CustomTextField(
                  label: 'Full Name',
                  controller: _fullNameController,
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 16),

                // University Name
                CustomTextField(
                  label: 'University Name',
                  controller: _universityController,
                  validator: (v) => Validators.requiredField(v, 'University'),
                ),
                const SizedBox(height: 16),

                // Department & Semester Row
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: CustomTextField(
                        label: 'Department',
                        controller: _departmentController,
                        validator: (v) =>
                            Validators.requiredField(v, 'Department'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: CustomTextField(
                        label: 'Semester',
                        controller: _semesterController,
                        validator: (v) =>
                            Validators.requiredField(v, 'Semester'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Campus / Location
                CustomTextField(
                  label: 'Campus / Location (Optional)',
                  hint: 'North Campus, Library, etc.',
                  controller: _locationController,
                  prefixIcon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 16),

                // Availability Dropdown
                const Text(
                  'Availability',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _availability,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  items: AppConstants.availabilityOptions.map((opt) {
                    return DropdownMenuItem(value: opt, child: Text(opt));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _availability = val);
                  },
                ),
                const SizedBox(height: 16),

                // Learning Method Dropdown
                const Text(
                  'Preferred Learning Method',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _learningMethod,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  items: AppConstants.learningMethods.map((m) {
                    return DropdownMenuItem(value: m, child: Text(m));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _learningMethod = val);
                  },
                ),
                const SizedBox(height: 16),

                // Bio
                CustomTextField(
                  label: 'Bio',
                  hint: 'Share a few words about yourself, your interests, and learning style...',
                  controller: _bioController,
                  maxLines: 4,
                ),
                const SizedBox(height: 28),

                // Save Button
                CustomButton(
                  text: 'Save Changes',
                  isLoading: _isLoading,
                  icon: Icons.check,
                  onPressed: _handleSave,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
