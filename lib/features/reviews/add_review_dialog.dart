import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/rating_stars.dart';
import '../../models/review_model.dart';

class AddReviewDialog extends ConsumerStatefulWidget {
  final String exchangeId;
  final String revieweeId;
  final String revieweeName;

  const AddReviewDialog({
    super.key,
    required this.exchangeId,
    required this.revieweeId,
    required this.revieweeName,
  });

  static Future<void> show(
    BuildContext context, {
    required String exchangeId,
    required String revieweeId,
    required String revieweeName,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AddReviewDialog(
        exchangeId: exchangeId,
        revieweeId: revieweeId,
        revieweeName: revieweeName,
      ),
    );
  }

  @override
  ConsumerState<AddReviewDialog> createState() => _AddReviewDialogState();
}

class _AddReviewDialogState extends ConsumerState<AddReviewDialog> {
  int _rating = 5;
  final _commentController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final currentUser = ref.read(currentUserProvider).value;
    if (currentUser == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final review = ReviewModel(
        reviewId: '',
        exchangeId: widget.exchangeId,
        reviewerId: currentUser.uid,
        reviewerName: currentUser.fullName,
        reviewerPhoto: currentUser.profileImage,
        revieweeId: widget.revieweeId,
        rating: _rating.toDouble(),
        comment: _commentController.text.trim(),
        createdAt: DateTime.now(),
      );

      await ref.read(reviewRepositoryProvider).addReview(review);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Thank you! Review submitted for ${widget.revieweeName}.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Rate ${widget.revieweeName}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'How was your skill exchange experience? Your review helps build peer trust in the university community.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
            ),
            const SizedBox(height: 20),

            // Star Rating
            RatingStars(
              rating: _rating.toDouble(),
              size: 36,
              isInteractive: true,
              onRatingSelected: (stars) {
                setState(() => _rating = stars);
              },
            ),
            const SizedBox(height: 8),
            Text(
              '$_rating of 5 Stars',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 20),

            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
            ],

            CustomTextField(
              label: 'Written Review (Optional)',
              hint: 'Punctual, friendly, explained concepts clearly...',
              controller: _commentController,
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
          text: 'Submit Review',
          isLoading: _isLoading,
          onPressed: _handleSubmit,
        ),
      ],
    );
  }
}
