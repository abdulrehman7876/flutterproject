import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/demo_seed_service.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _pushNotificationsEnabled = true;

  void _showChangePasswordDialog() {
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;
    String? error;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Change Password'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null) ...[
                    Text(error!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                    const SizedBox(height: 8),
                  ],
                  CustomTextField(
                    label: 'New Password',
                    controller: passwordController,
                    isPassword: true,
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Confirm New Password',
                    controller: confirmController,
                    isPassword: true,
                    validator: (v) => Validators.confirmPassword(v, passwordController.text),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              CustomButton(
                text: 'Update Password',
                isLoading: isLoading,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  setDialogState(() {
                    isLoading = true;
                    error = null;
                  });
                  try {
                    await ref.read(authRepositoryProvider).updatePassword(passwordController.text);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Password updated successfully!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  } catch (e) {
                    setDialogState(() {
                      error = e.toString();
                      isLoading = false;
                    });
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteAccountDialog() {
    final confirmed = showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'Are you sure you want to permanently delete your SkillBridge account? All your skills, requests, and profile data will be permanently removed.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );

    confirmed.then((val) async {
      if (val == true) {
        final uid = ref.read(currentUserIdProvider);
        if (uid != null) {
          try {
            await ref.read(userRepositoryProvider).deleteUserData(uid);
            await ref.read(authRepositoryProvider).deleteAccount();
            if (mounted) {
              context.go('/login');
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error deleting account: $e'), backgroundColor: AppColors.error),
              );
            }
          }
        }
      }
    });
  }

  void _showInfoDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(content, style: const TextStyle(fontSize: 13, height: 1.5)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Section 1: Account
          const Text(
            'ACCOUNT',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMutedLight, letterSpacing: 0.5),
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline, color: AppColors.primary),
                  title: const Text('Edit Profile Information'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () => context.push('/edit-profile'),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: _showChangePasswordDialog,
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.block, color: AppColors.primary),
                  title: const Text('Blocked Students'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () => context.push('/settings/blocked-users'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 2: Preferences
          const Text(
            'PREFERENCES',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMutedLight, letterSpacing: 0.5),
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Requests, messages & sessions', style: TextStyle(fontSize: 11)),
                  value: _pushNotificationsEnabled,
                  onChanged: (val) {
                    setState(() => _pushNotificationsEnabled = val);
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.group_add_outlined, color: AppColors.primary),
                  title: const Text('Load Sample Students'),
                  subtitle: const Text('Populate pre-registered demo students for testing'),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      final count = await DemoSeedService.seedDemoStudents();
                      ref.invalidate(allStudentsProvider);
                      ref.invalidate(allSkillsProvider);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            count > 0
                                ? 'Added $count sample students to SkillBridge!'
                                : 'Sample students are already loaded.',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Could not load sample students: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 3: Admin Console (Only visible if user.isAdmin)
          if (user != null && user.isAdmin) ...[
            const Text(
              'ADMINISTRATION',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMutedLight, letterSpacing: 0.5),
            ),
            const SizedBox(height: 6),
            Card(
              child: ListTile(
                leading: const Icon(Icons.security_rounded, color: AppColors.warning),
                title: const Text('Community Moderation Console'),
                subtitle: const Text('Review reported users & suspend accounts', style: TextStyle(fontSize: 11)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () => context.push('/admin/moderation'),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Section 4: Support & About
          const Text(
            'SUPPORT & LEGAL',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMutedLight, letterSpacing: 0.5),
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help_outline_rounded, color: AppColors.primary),
                  title: const Text('Help & Support'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () => _showInfoDialog(
                    'SkillBridge Help & Support',
                    'SkillBridge connects university students to barter practical skills.\n\nHow to get started:\n1. Add skills you can teach in Profile.\n2. Add skills you want to learn.\n3. Explore matched students and send an exchange request.\n4. Once accepted, chat and arrange learning sessions.\n5. Both confirm completion to leave peer reviews!\n\nFor support, contact: support@skillbridge.edu',
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                  title: const Text('About SkillBridge'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () => _showInfoDialog(
                    'About SkillBridge',
                    'SkillBridge Version 1.0.0\n\nA student-to-student skill exchange mobile platform built with Flutter & Firebase.\n\nDesigned to foster university learning communities without monetary barriers.',
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.description_outlined, color: AppColors.primary),
                  title: const Text('Terms & Conditions'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () => _showInfoDialog(
                    'Terms & Conditions',
                    'By using SkillBridge, you agree to:\n• Treat all university peers with dignity and respect.\n• Never conduct monetary transactions or commercial solicitations.\n• Respect scheduled study sessions and adhere to university academic integrity standards.',
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.primary),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () => _showInfoDialog(
                    'Privacy Policy',
                    'SkillBridge values student privacy.\n\n• Your university email is kept strictly private and never publicly exposed to other students.\n• Chat messages are secured and only accessible by participating students.\n• You can delete your account and associated profile data at any time.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 5: Session Actions
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: AppColors.warning),
                  title: const Text('Log Out', style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.w600)),
                  onTap: () async {
                    await ref.read(authRepositoryProvider).signOut();
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined, color: AppColors.error),
                  title: const Text('Delete Account', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
                  onTap: _showDeleteAccountDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
