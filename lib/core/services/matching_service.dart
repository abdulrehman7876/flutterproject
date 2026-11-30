import '../../models/skill_model.dart';
import '../../models/user_model.dart';

/// Compatibility Match Result between two students
class StudentMatchResult {
  final UserModel student;
  final bool isMutualMatch;
  final bool isPartialMatch;
  final List<String> complementaryTeachingSkills; // Skills this student teaches that current user wants
  final List<String> complementaryLearningSkills; // Skills this student wants that current user teaches
  final int matchScore; // 0 - 100+
  final bool sameUniversity;
  final bool compatibleAvailability;

  const StudentMatchResult({
    required this.student,
    required this.isMutualMatch,
    required this.isPartialMatch,
    required this.complementaryTeachingSkills,
    required this.complementaryLearningSkills,
    required this.matchScore,
    required this.sameUniversity,
    required this.compatibleAvailability,
  });
}

/// Service that computes complementary skill matches between students
class MatchingService {
  MatchingService._();

  /// Calculates matches between the current user and a list of candidate students
  static List<StudentMatchResult> calculateMatches({
    required UserModel currentUser,
    required List<SkillModel> currentUserTeachingSkills,
    required List<SkillModel> currentUserLearningSkills,
    required List<UserModel> candidateStudents,
    required List<SkillModel> allSkills,
  }) {
    // Current user skill name lookup sets (normalized lowercase)
    final userTeachingNames = currentUserTeachingSkills
        .map((s) => s.skillName.trim().toLowerCase())
        .toSet();
    final userLearningNames = currentUserLearningSkills
        .map((s) => s.skillName.trim().toLowerCase())
        .toSet();

    // Group all skills by userId
    final skillsByUserId = <String, List<SkillModel>>{};
    for (final skill in allSkills) {
      skillsByUserId.putIfAbsent(skill.userId, () => []).add(skill);
    }

    final results = <StudentMatchResult>[];

    for (final candidate in candidateStudents) {
      if (candidate.uid == currentUser.uid || !candidate.isActive) continue;

      final candidateSkills = skillsByUserId[candidate.uid] ?? [];
      final candidateTeaching = candidateSkills
          .where((s) => s.isTeaching)
          .toList();
      final candidateLearning = candidateSkills
          .where((s) => s.isLearning)
          .toList();

      // What candidate teaches that user wants to learn
      final complementaryTeaching = <String>[];
      for (final s in candidateTeaching) {
        if (userLearningNames.contains(s.skillName.trim().toLowerCase())) {
          complementaryTeaching.add(s.skillName);
        }
      }

      // What candidate wants to learn that user teaches
      final complementaryLearning = <String>[];
      for (final s in candidateLearning) {
        if (userTeachingNames.contains(s.skillName.trim().toLowerCase())) {
          complementaryLearning.add(s.skillName);
        }
      }

      final bool isMutual =
          complementaryTeaching.isNotEmpty && complementaryLearning.isNotEmpty;
      final bool isPartial =
          complementaryTeaching.isNotEmpty || complementaryLearning.isNotEmpty;

      final bool sameUniversity = currentUser.university.isNotEmpty &&
          candidate.university.isNotEmpty &&
          currentUser.university.trim().toLowerCase() ==
              candidate.university.trim().toLowerCase();

      final bool compatibleAvailability =
          currentUser.availability == 'Flexible' ||
          candidate.availability == 'Flexible' ||
          currentUser.availability == candidate.availability;

      // Calculate composite match score
      int score = 0;
      if (isMutual) {
        score += 50;
      } else if (isPartial) {
        score += 25;
      }
      if (sameUniversity) {
        score += 15;
      }
      if (compatibleAvailability) {
        score += 10;
      }
      // Weight profile completion up to 10 points
      score += (candidate.profileCompletionPercentage * 0.1).round();

      results.add(StudentMatchResult(
        student: candidate,
        isMutualMatch: isMutual,
        isPartialMatch: isPartial,
        complementaryTeachingSkills: complementaryTeaching,
        complementaryLearningSkills: complementaryLearning,
        matchScore: score,
        sameUniversity: sameUniversity,
        compatibleAvailability: compatibleAvailability,
      ));
    }

    // Sort descending by match score, placing mutual matches first
    results.sort((a, b) {
      if (a.isMutualMatch && !b.isMutualMatch) return -1;
      if (!a.isMutualMatch && b.isMutualMatch) return 1;
      return b.matchScore.compareTo(a.matchScore);
    });

    return results;
  }
}
