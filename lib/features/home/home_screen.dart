import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/demo_seed_service.dart';
import '../../core/services/matching_service.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/skeleton_loader.dart';
import '../../core/widgets/student_avatar.dart';
import '../../core/widgets/student_card.dart';
import '../../models/exchange_request_model.dart';
import '../../models/skill_model.dart';
import '../../models/user_model.dart';
import '../exchange_requests/send_request_dialog.dart';

/// ============================================================================
/// SkillBridge — Student Dashboard (Home Screen)
/// ============================================================================
/// This screen serves as the primary hub for logged-in university students.
/// 
/// Key Concepts for Project Presentation / Viva:
/// 1. Architecture: Clean separation of UI, State (Riverpod), and Data (Firestore).
/// 2. Reactive UI: Uses [ConsumerWidget] and `ref.watch()` to automatically rebuild
///    whenever user profile, requests, or skills update in real-time.
/// 3. Modular Widget Design: Each dashboard section is extracted into a dedicated,
///    reusable helper method for readability and easy maintenance.
/// 4. Responsive Design: Uses [Expanded] and [TextOverflow.ellipsis] to prevent
///    pixel overflow on different Android screen sizes.
/// ============================================================================
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // -------------------------------------------------------------------------
    // 1. Reactive State Observers (Riverpod)
    // -------------------------------------------------------------------------
    // Watches the current logged-in user profile stream from Cloud Firestore
    final currentUserAsync = ref.watch(currentUserProvider);

    // Watches unread notifications count for the app bar badge
    final unreadNotifCount = ref.watch(unreadNotificationsCountProvider).value ?? 0;

    // Watches incoming exchange requests (filters pending ones)
    final incomingRequests = ref.watch(incomingRequestsProvider).value ?? [];
    final pendingRequests = incomingRequests.where((r) => r.isPending).toList();

    // Watches all skills & peer match recommendations
    final allSkills = ref.watch(allSkillsProvider).value ?? [];
    final matches = ref.watch(recommendedMatchesProvider);
    final popularSkillsAsync = ref.watch(popularSkillsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: _buildAppBar(context, unreadNotifCount),
      body: currentUserAsync.when(
        // Loading state: displays smooth shimmer skeleton while fetching data
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: StudentCardSkeletonList(count: 3),
        ),
        // Error state: shows clear error message if network or permission fails
        error: (err, stack) => Center(
          child: Text('Error loading student profile: $err'),
        ),
        // Data ready: renders full personalized dashboard
        data: (currentUser) {
          if (currentUser == null) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Setting up your profile…',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Automatically populate sample registered students if none exist yet
          DemoSeedService.seedIfEmpty(currentUid: currentUser.uid);

          return RefreshIndicator(
            onRefresh: () async {
              // Pull-to-refresh: invalidates providers to fetch fresh Firestore data
              ref.invalidate(allStudentsProvider);
              ref.invalidate(allSkillsProvider);
              ref.invalidate(currentUserProvider);
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section 1: Personalized Greeting & Avatar
                  _buildGreetingHeader(currentUser),
                  const SizedBox(height: 16),

                  // Section 2: Profile Completion Progress Card
                  if (currentUser.profileCompletionPercentage < 100) ...[
                    _buildProfileCompletionCard(context, currentUser),
                    const SizedBox(height: 20),
                  ],

                  // Section 3: Quick Search Shortcut Bar (Safe from overflow)
                  _buildSearchBar(context),
                  const SizedBox(height: 24),

                  // Section 4: Pending Exchange Requests Alert Banner
                  if (pendingRequests.isNotEmpty) ...[
                    _buildPendingRequestsBanner(context, pendingRequests),
                    const SizedBox(height: 24),
                  ],

                  // Section 5: Campus Popular Skills Chips
                  _buildPopularSkillsSection(context, popularSkillsAsync),
                  const SizedBox(height: 24),

                  // Section 6: Recommended Skill Partners List
                  _buildRecommendedPartnersSection(
                    context,
                    matches: matches,
                    allSkills: allSkills,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ===========================================================================
  // UI Helper Methods (Modular & Clean for Code Walkthroughs)
  // ===========================================================================

  /// App Bar with Logo and Notification Badge
  AppBar _buildAppBar(BuildContext context, int unreadNotifCount) {
    return AppBar(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          const Text(
            AppConstants.appName,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Badge(
            isLabelVisible: unreadNotifCount > 0,
            label: Text('$unreadNotifCount', style: const TextStyle(fontSize: 10)),
            child: const Icon(Icons.notifications_outlined),
          ),
          tooltip: 'Notifications',
          onPressed: () => context.push('/notifications'),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// Section 1: Personalized Greeting & Academic Info
  Widget _buildGreetingHeader(UserModel currentUser) {
    return Row(
      children: [
        StudentAvatar(
          imageUrl: currentUser.profileImage,
          name: currentUser.fullName,
          radius: 22,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${currentUser.fullName.split(" ").first} 👋',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              Text(
                '${currentUser.university} • ${currentUser.department}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondaryLight,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Section 2: Profile Completion Banner (Nudges user to add skills & bio)
  Widget _buildProfileCompletionCard(BuildContext context, UserModel currentUser) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profile Completion',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                '${currentUser.profileCompletionPercentage}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: currentUser.profileCompletionPercentage / 100,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Add your bio & skills to unlock better matches',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => context.push('/edit-profile'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Complete Profile',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Section 3: Quick Search Bar
  /// Protected with [Expanded] and [TextOverflow.ellipsis] to prevent pixel overflow
  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/explore'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: const [
            Icon(Icons.search, color: AppColors.textMutedLight, size: 20),
            SizedBox(width: 10),
            // Expanded guarantees the text will adapt to all device widths
            Expanded(
              child: Text(
                'Search skills (e.g. Flutter, UI/UX, Python)...',
                style: TextStyle(color: AppColors.textMutedLight, fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section 4: Pending Exchange Requests Alert Banner
  Widget _buildPendingRequestsBanner(
    BuildContext context,
    List<ExchangeRequestModel> pendingRequests,
  ) {
    return GestureDetector(
      onTap: () => context.go('/requests'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.swap_horiz,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${pendingRequests.length} Pending Exchange ${pendingRequests.length == 1 ? "Request" : "Requests"}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    '${pendingRequests.first.senderName} wants to exchange skills with you.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondaryLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  /// Section 5: Campus Popular Skills Chips
  Widget _buildPopularSkillsSection(
    BuildContext context,
    AsyncValue<List<String>> popularSkillsAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular Skills on Campus',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 10),
        popularSkillsAsync.when(
          loading: () => const SizedBox(height: 36),
          error: (error, stack) => const SizedBox(),
          data: (skills) {
            final list = skills.isNotEmpty
                ? skills
                : ['Flutter', 'Python', 'Graphic Design', 'Figma', 'React', 'Data Science'];
            return SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                separatorBuilder: (_, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final skillName = list[index];
                  return ActionChip(
                    label: Text(
                      skillName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: AppColors.borderLight),
                    ),
                    onPressed: () {
                      context.go('/explore?skill=$skillName');
                    },
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  /// Section 6: Recommended Skill Partners
  Widget _buildRecommendedPartnersSection(
    BuildContext context, {
    required List<StudentMatchResult> matches,
    required List<SkillModel> allSkills,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                'Recommended Skill Partners',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/explore'),
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (matches.isEmpty)
          EmptyStateView(
            icon: Icons.people_outline_rounded,
            title: 'Discovering Peers...',
            message:
                'Add what you want to learn in your profile to see students with complementary skills!',
            actionText: 'Manage My Skills',
            onAction: () => context.push('/manage-skills'),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: matches.take(5).length,
            itemBuilder: (context, index) {
              final match = matches[index];
              final student = match.student;
              final studentSkills =
                  allSkills.where((s) => s.userId == student.uid).toList();
              final teaching = studentSkills.where((s) => s.isTeaching).toList();
              final learning = studentSkills.where((s) => s.isLearning).toList();

              return StudentCard(
                student: student,
                teachingSkills: teaching,
                learningSkills: learning,
                isMutualMatch: match.isMutualMatch,
                isPartialMatch: match.isPartialMatch,
                onViewProfile: () => context.push('/student/${student.uid}'),
                onSendRequest: () {
                  SendRequestDialog.show(
                    context,
                    targetStudent: student,
                    targetTeachingSkills: teaching,
                  );
                },
              );
            },
          ),
      ],
    );
  }
}
