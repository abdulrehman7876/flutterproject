import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../../models/skill_model.dart';
import '../../models/user_model.dart';
import 'custom_button.dart';
import 'skill_chip.dart';
import 'student_avatar.dart';

/// Attractive Student Profile Card for Home feed & Explore results
class StudentCard extends StatelessWidget {
  final UserModel student;
  final List<SkillModel> teachingSkills;
  final List<SkillModel> learningSkills;
  final bool isMutualMatch;
  final bool isPartialMatch;
  final VoidCallback onViewProfile;
  final VoidCallback onSendRequest;

  const StudentCard({
    super.key,
    required this.student,
    required this.teachingSkills,
    required this.learningSkills,
    this.isMutualMatch = false,
    this.isPartialMatch = false,
    required this.onViewProfile,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isMutualMatch
              ? AppColors.mutualMatch.withValues(alpha: 0.4)
              : AppColors.borderLight,
          width: isMutualMatch ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Avatar + Name + University + Match Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StudentAvatar(
                  imageUrl: student.profileImage,
                  name: student.fullName,
                  radius: 26,
                  showOnlineIndicator: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              student.fullName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimaryLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isMutualMatch) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.mutualMatchBackground,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'MUTUAL MATCH',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.mutualMatch,
                                ),
                              ),
                            ),
                          ] else if (isPartialMatch) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.partialMatchBackground,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'SKILL MATCH',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.partialMatch,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${student.university} • ${student.department}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondaryLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.schedule, size: 13, color: AppColors.textMutedLight),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              student.availability,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMutedLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textMutedLight),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              student.preferredLearningMethod,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMutedLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Teaching Skills Section
            const Text(
              'CAN TEACH:',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            if (teachingSkills.isEmpty)
              const Text(
                'No skills listed yet',
                style: TextStyle(fontSize: 12, color: AppColors.textMutedLight, fontStyle: FontStyle.italic),
              )
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: teachingSkills
                    .take(3)
                    .map((s) => SkillChip(
                          skillName: s.skillName,
                          proficiencyLevel: s.proficiencyLevel,
                          type: SkillChipType.teaching,
                          compact: true,
                        ))
                    .toList(),
              ),

            const SizedBox(height: 10),

            // Learning Skills Section
            const Text(
              'WANTS TO LEARN:',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.secondaryDark,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            if (learningSkills.isEmpty)
              const Text(
                'No learning goals listed',
                style: TextStyle(fontSize: 12, color: AppColors.textMutedLight, fontStyle: FontStyle.italic),
              )
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: learningSkills
                    .take(3)
                    .map((s) => SkillChip(
                          skillName: s.skillName,
                          type: SkillChipType.learning,
                          compact: true,
                        ))
                    .toList(),
              ),

            const SizedBox(height: 16),

            // Action Buttons: View Profile & Send Request
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'View Profile',
                    variant: ButtonVariant.outlined,
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    onPressed: onViewProfile,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomButton(
                    text: 'Send Request',
                    variant: ButtonVariant.primary,
                    icon: Icons.send_rounded,
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    onPressed: onSendRequest,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
