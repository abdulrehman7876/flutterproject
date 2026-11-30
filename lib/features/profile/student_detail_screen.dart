import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/rating_stars.dart';
import '../../core/widgets/skill_chip.dart';
import '../../core/widgets/student_avatar.dart';
import '../../models/review_model.dart';
import '../../models/skill_model.dart';
import '../../models/user_model.dart';
import '../exchange_requests/send_request_dialog.dart';
import '../safety/report_dialog.dart';

class StudentDetailScreen extends ConsumerStatefulWidget {
  final String studentId;

  const StudentDetailScreen({super.key, required this.studentId});

  @override
  ConsumerState<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends ConsumerState<StudentDetailScreen> {
  UserModel? _student;
  List<SkillModel> _teachingSkills = [];
  List<SkillModel> _learningSkills = [];
  List<ReviewModel> _reviews = [];
  double _avgRating = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final userRepo = ref.read(userRepositoryProvider);
      final skillRepo = ref.read(skillRepositoryProvider);
      final reviewRepo = ref.read(reviewRepositoryProvider);

      final student = await userRepo.getUser(widget.studentId);
      final teaching = await skillRepo.getTeachingSkills(widget.studentId);
      final learning = await skillRepo.getLearningSkills(widget.studentId);
      final reviews = await reviewRepo.getStudentReviews(widget.studentId);
      final avg = await reviewRepo.getAverageRating(widget.studentId);

      if (mounted) {
        setState(() {
          _student = student;
          _teachingSkills = teaching;
          _learningSkills = learning;
          _reviews = reviews;
          _avgRating = avg;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _blockStudent() async {
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null || _student == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Block ${_student!.fullName}?'),
        content: const Text(
          'They will not be able to send you exchange requests or messages, and their profile will be hidden from your feed.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Block'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(moderationRepositoryProvider).blockUser(currentUserId, _student!.uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_student!.fullName} has been blocked.')),
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_student == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Student profile not found.')),
      );
    }

    final student = _student!;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(student.fullName),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'report') {
                ReportDialog.show(
                  context,
                  reportedUserId: student.uid,
                  reportedUserName: student.fullName,
                );
              } else if (value == 'block') {
                _blockStudent();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, size: 18, color: AppColors.warning),
                    SizedBox(width: 8),
                    Text('Report Student'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(Icons.block, size: 18, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Block Student'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Send Request',
                  icon: Icons.swap_horiz,
                  onPressed: () {
                    SendRequestDialog.show(
                      context,
                      targetStudent: student,
                      targetTeachingSkills: _teachingSkills,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card
            Center(
              child: Column(
                children: [
                  StudentAvatar(
                    imageUrl: student.profileImage,
                    name: student.fullName,
                    radius: 44,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    student.fullName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${student.university} • ${student.department}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    student.semester,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMutedLight,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Rating pill
                  if (_reviews.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RatingStars(rating: _avgRating, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${_avgRating.toStringAsFixed(1)} (${_reviews.length} ${_reviews.length == 1 ? "review" : "reviews"})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Bio
            if (student.bio.isNotEmpty) ...[
              const Text(
                'About',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                student.bio,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondaryLight,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Availability & Mode Cards
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.schedule, size: 16, color: AppColors.primary),
                            SizedBox(width: 6),
                            Text('Availability', style: TextStyle(fontSize: 11, color: AppColors.textMutedLight)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          student.availability,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.devices_outlined, size: 16, color: AppColors.secondaryDark),
                            SizedBox(width: 6),
                            Text('Learning Method', style: TextStyle(fontSize: 11, color: AppColors.textMutedLight)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          student.preferredLearningMethod,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Skills I Can Teach
            const Text(
              'Skills I Can Teach',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (_teachingSkills.isEmpty)
              const Text('No skills listed yet', style: TextStyle(color: AppColors.textMutedLight))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _teachingSkills.length,
                separatorBuilder: (_, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final s = _teachingSkills[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkillChip(
                          skillName: s.skillName,
                          category: s.category,
                          type: SkillChipType.teaching,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${s.proficiencyLevel} Proficiency',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              if (s.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  s.description,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),

            // Skills I Want to Learn
            const Text(
              'Skills I Want to Learn',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (_learningSkills.isEmpty)
              const Text('No learning goals listed', style: TextStyle(color: AppColors.textMutedLight))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _learningSkills
                    .map((s) => SkillChip(
                          skillName: s.skillName,
                          category: s.category,
                          type: SkillChipType.learning,
                        ))
                    .toList(),
              ),
            const SizedBox(height: 28),

            // Peer Reviews
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Reviews & Feedback',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_reviews.length} Total',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_reviews.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: const Center(
                  child: Text(
                    'No reviews yet. Complete an exchange with this student to write the first review!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _reviews.length,
                separatorBuilder: (_, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final review = _reviews[index];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StudentAvatar(
                              imageUrl: review.reviewerPhoto,
                              name: review.reviewerName,
                              radius: 16,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    review.reviewerName,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    Formatters.formatDate(review.createdAt),
                                    style: const TextStyle(fontSize: 10, color: AppColors.textMutedLight),
                                  ),
                                ],
                              ),
                            ),
                            RatingStars(rating: review.rating, size: 14),
                          ],
                        ),
                        if (review.comment.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            review.comment,
                            style: const TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
