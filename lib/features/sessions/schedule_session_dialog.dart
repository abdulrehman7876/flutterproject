import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/session_model.dart';

class ScheduleSessionDialog extends ConsumerStatefulWidget {
  final String exchangeId;
  final String partnerId;
  final String partnerName;

  const ScheduleSessionDialog({
    super.key,
    required this.exchangeId,
    required this.partnerId,
    required this.partnerName,
  });

  static Future<void> show(
    BuildContext context, {
    required String exchangeId,
    required String partnerId,
    required String partnerName,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ScheduleSessionDialog(
        exchangeId: exchangeId,
        partnerId: partnerId,
        partnerName: partnerName,
      ),
    );
  }

  @override
  ConsumerState<ScheduleSessionDialog> createState() =>
      _ScheduleSessionDialogState();
}

class _ScheduleSessionDialogState extends ConsumerState<ScheduleSessionDialog> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 14, minute: 0);
  int _durationMinutes = 60;
  String _learningMethod = 'Online';
  final _locationController = TextEditingController();
  final _linkController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _locationController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _handlePropose() async {
    final currentUser = ref.read(currentUserProvider).value;
    if (currentUser == null) return;

    setState(() => _isLoading = true);

    try {
      final scheduledDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final session = SessionModel(
        sessionId: '',
        exchangeId: widget.exchangeId,
        proposedBy: currentUser.uid,
        scheduledDate: scheduledDateTime,
        startTime: _selectedTime.format(context),
        durationMinutes: _durationMinutes,
        learningMethod: _learningMethod,
        meetingLocation: _locationController.text.trim(),
        meetingLink: _linkController.text.trim(),
        status: AppConstants.sessionProposed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(sessionRepositoryProvider).proposeSession(
            session: session,
            partnerId: widget.partnerId,
            proposerName: currentUser.fullName,
          );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Study session proposed to ${widget.partnerName}!'),
            backgroundColor: AppColors.success,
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
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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

            Text(
              'Schedule Session with ${widget.partnerName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Coordinate date, duration, and meeting link/location for your peer learning session.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
            ),
            const SizedBox(height: 20),

            // Date & Time pickers
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.borderLight),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            Formatters.formatShortDate(_selectedDate),
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.borderLight),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            _selectedTime.format(context),
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Duration selector
            const Text('Duration', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            Row(
              children: [30, 45, 60, 90].map((dur) {
                final isSelected = _durationMinutes == dur;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$dur mins'),
                    selected: isSelected,
                    onSelected: (sel) {
                      if (sel) setState(() => _durationMinutes = dur);
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Online vs In-person
            const Text('Format', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            Row(
              children: ['Online', 'In-Person'].map((f) {
                final isSelected = _learningMethod == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: isSelected,
                    onSelected: (sel) {
                      if (sel) setState(() => _learningMethod = f);
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            if (_learningMethod == 'Online')
              CustomTextField(
                label: 'Meeting Link (Google Meet / Zoom)',
                hint: 'https://meet.google.com/abc-defg-hij',
                controller: _linkController,
                prefixIcon: Icons.video_call_outlined,
              )
            else
              CustomTextField(
                label: 'Campus Meeting Location',
                hint: 'Library Study Room 3B, North Campus Cafe...',
                controller: _locationController,
                prefixIcon: Icons.place_outlined,
              ),

            const SizedBox(height: 24),

            CustomButton(
              text: 'Propose Session',
              isLoading: _isLoading,
              icon: Icons.send_rounded,
              onPressed: _handlePropose,
            ),
          ],
        ),
      ),
    );
  }
}
