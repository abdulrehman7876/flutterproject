import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/report_model.dart';

/// Modal dialog for reporting abusive, inappropriate, or policy-violating behavior
class ReportDialog extends ConsumerStatefulWidget {
  final String reportedUserId;
  final String reportedUserName;
  final String? reportedContentId;

  const ReportDialog({
    super.key,
    required this.reportedUserId,
    required this.reportedUserName,
    this.reportedContentId,
  });

  static Future<void> show(
    BuildContext context, {
    required String reportedUserId,
    required String reportedUserName,
    String? reportedContentId,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ReportDialog(
        reportedUserId: reportedUserId,
        reportedUserName: reportedUserName,
        reportedContentId: reportedContentId,
      ),
    );
  }

  @override
  ConsumerState<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<ReportDialog> {
  String _selectedReason = AppConstants.reportReasons.first;
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final moderationRepo = ref.read(moderationRepositoryProvider);
      final report = ReportModel(
        reportId: '',
        reporterId: currentUserId,
        reportedUserId: widget.reportedUserId,
        reportedContentId: widget.reportedContentId ?? '',
        reason: _selectedReason,
        description: _descriptionController.text.trim(),
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await moderationRepo.reportUser(report);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report submitted. Our moderation team will review this shortly.'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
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
    return AlertDialog(
      title: Text('Report ${widget.reportedUserName}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Help keep SkillBridge safe and constructive for all university students. Select a reason:',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedReason,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: AppConstants.reportReasons.map((reason) {
                return DropdownMenuItem(
                  value: reason,
                  child: Text(reason, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedReason = val);
              },
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Details (Optional)',
              hint: 'Describe what happened...',
              controller: _descriptionController,
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        CustomButton(
          text: 'Submit Report',
          variant: ButtonVariant.danger,
          isLoading: _isLoading,
          onPressed: _submitReport,
        ),
      ],
    );
  }
}
