import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/student_avatar.dart';
import '../../models/exchange_request_model.dart';
import '../../models/skill_model.dart';
import '../../models/user_model.dart';

/// Modal dialog allowing a student to pair an offered skill with a requested skill
class SendRequestDialog extends ConsumerStatefulWidget {
  final UserModel targetStudent;
  final List<SkillModel> targetTeachingSkills;

  const SendRequestDialog({
    super.key,
    required this.targetStudent,
    required this.targetTeachingSkills,
  });

  static Future<void> show(
    BuildContext context, {
    required UserModel targetStudent,
    required List<SkillModel> targetTeachingSkills,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SendRequestDialog(
        targetStudent: targetStudent,
        targetTeachingSkills: targetTeachingSkills,
      ),
    );
  }

  @override
  ConsumerState<SendRequestDialog> createState() => _SendRequestDialogState();
}

class _SendRequestDialogState extends ConsumerState<SendRequestDialog> {
  SkillModel? _selectedOfferedSkill;
  SkillModel? _selectedRequestedSkill;
  final _messageController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.targetTeachingSkills.isNotEmpty) {
      _selectedRequestedSkill = widget.targetTeachingSkills.first;
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final currentUser = ref.read(currentUserProvider).value;
    if (currentUser == null) return;

    // Email verification check
    final authRepo = ref.read(authRepositoryProvider);
    if (!authRepo.isEmailVerified && !currentUser.isEmailVerified) {
      setState(() {
        _errorMessage =
            'Please verify your university email before sending exchange requests.';
      });
      return;
    }

    if (_selectedOfferedSkill == null) {
      setState(() {
        _errorMessage = 'Please select a skill you will teach.';
      });
      return;
    }

    if (_selectedRequestedSkill == null) {
      setState(() {
        _errorMessage = 'Please select a skill you want to learn.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final exchangeRepo = ref.read(exchangeRepositoryProvider);
      final request = ExchangeRequestModel(
        requestId: '',
        senderId: currentUser.uid,
        receiverId: widget.targetStudent.uid,
        offeredSkillId: _selectedOfferedSkill!.skillId,
        requestedSkillId: _selectedRequestedSkill!.skillId,
        offeredSkillName: _selectedOfferedSkill!.skillName,
        requestedSkillName: _selectedRequestedSkill!.skillName,
        senderName: currentUser.fullName,
        senderUniversity: currentUser.university,
        receiverName: widget.targetStudent.fullName,
        message: _messageController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await exchangeRepo.sendExchangeRequest(request);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Exchange request sent to ${widget.targetStudent.fullName}!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final myTeachingSkills = ref.watch(currentUserTeachingSkillsProvider);

    // Default selection for offered skill if available
    if (_selectedOfferedSkill == null && myTeachingSkills.isNotEmpty) {
      _selectedOfferedSkill = myTeachingSkills.first;
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header
            Row(
              children: [
                StudentAvatar(
                  imageUrl: widget.targetStudent.profileImage,
                  name: widget.targetStudent.fullName,
                  radius: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Propose Exchange with ${widget.targetStudent.fullName}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        widget.targetStudent.university,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // 1. Skill I will teach
            const Text(
              '1. Skill You Will Teach',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 6),
            if (myTeachingSkills.isEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.warning, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: const Text(
                        'You have not added any teaching skills to your profile yet.',
                        style: TextStyle(fontSize: 12, color: AppColors.warning),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/manage-skills');
                      },
                      child: const Text('Add Skill'),
                    ),
                  ],
                ),
              ),
            ] else
              DropdownButtonFormField<SkillModel>(
                initialValue: _selectedOfferedSkill,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: myTeachingSkills.map((skill) {
                  return DropdownMenuItem(
                    value: skill,
                    child: Text('${skill.skillName} (${skill.proficiencyLevel})'),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedOfferedSkill = val;
                  });
                },
              ),
            const SizedBox(height: 16),

            // 2. Skill requested from partner
            const Text(
              '2. Skill You Want to Learn',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 6),
            if (widget.targetTeachingSkills.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'This student has not listed any teaching skills yet.',
                  style: TextStyle(fontSize: 12, color: AppColors.warning),
                ),
              )
            else
              DropdownButtonFormField<SkillModel>(
                initialValue: _selectedRequestedSkill,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: widget.targetTeachingSkills.map((skill) {
                  return DropdownMenuItem(
                    value: skill,
                    child: Text('${skill.skillName} (${skill.proficiencyLevel})'),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedRequestedSkill = val;
                  });
                },
              ),
            const SizedBox(height: 16),

            // 3. Optional Message
            CustomTextField(
              label: 'Personal Note (Optional)',
              hint: 'Hi! I would love to learn Flutter from you and help you with Graphic Design.',
              controller: _messageController,
              maxLines: 3,
            ),
            const SizedBox(height: 20),

            // Submit Button
            CustomButton(
              text: 'Send Exchange Request',
              isLoading: _isLoading,
              icon: Icons.send_rounded,
              onPressed: (myTeachingSkills.isEmpty || widget.targetTeachingSkills.isEmpty)
                  ? null
                  : _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
