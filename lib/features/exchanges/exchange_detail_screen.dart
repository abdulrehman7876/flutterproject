import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/student_avatar.dart';
import '../../models/exchange_model.dart';
import '../../models/session_model.dart';
import '../../models/user_model.dart';
import '../reviews/add_review_dialog.dart';
import '../sessions/schedule_session_dialog.dart';

class ExchangeDetailScreen extends ConsumerStatefulWidget {
  final String exchangeId;

  const ExchangeDetailScreen({super.key, required this.exchangeId});

  @override
  ConsumerState<ExchangeDetailScreen> createState() =>
      _ExchangeDetailScreenState();
}

class _ExchangeDetailScreenState extends ConsumerState<ExchangeDetailScreen> {
  ExchangeModel? _exchange;
  UserModel? _partner;
  bool _isLoading = true;
  bool _hasReviewed = false;

  @override
  void initState() {
    super.initState();
    _loadExchange();
  }

  Future<void> _loadExchange() async {
    setState(() => _isLoading = true);
    try {
      final exchange =
          await ref.read(exchangeRepositoryProvider).getExchange(widget.exchangeId);
      final currentUserId = ref.read(currentUserIdProvider) ?? '';

      if (exchange != null) {
        final partnerId = exchange.getPartnerId(currentUserId);
        final partner =
            await ref.read(userRepositoryProvider).getUser(partnerId);
        final hasRev = await ref
            .read(reviewRepositoryProvider)
            .hasReviewed(exchange.exchangeId, currentUserId);

        if (mounted) {
          setState(() {
            _exchange = exchange;
            _partner = partner;
            _hasReviewed = hasRev;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openChat() async {
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null || _partner == null || _exchange == null) return;

    final conv = await ref.read(messagingRepositoryProvider).getOrCreateConversation(
          currentUserId: currentUserId,
          partnerId: _partner!.uid,
          exchangeId: _exchange!.exchangeId,
        );

    if (mounted) {
      context.push('/chat/${conv.conversationId}');
    }
  }

  Future<void> _handleConfirmCompletion() async {
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null || _exchange == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Exchange Completion?'),
        content: const Text(
          'Have you and your partner finished sharing skills? Once both students confirm, you can review each other.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not Yet'),
          ),
          CustomButton(
            text: 'Confirm Completion',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(exchangeRepositoryProvider)
          .requestExchangeCompletion(_exchange!.exchangeId, currentUserId);
      await _loadExchange();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Completion status updated!'),
            backgroundColor: AppColors.success,
          ),
        );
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

    if (_exchange == null || _partner == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Exchange not found.')),
      );
    }

    final exchange = _exchange!;
    final partner = _partner!;
    final currentUserId = ref.watch(currentUserIdProvider) ?? '';
    final hasUserConfirmed = exchange.hasUserConfirmedCompletion(currentUserId);
    final sessionsStream = ref
        .watch(sessionRepositoryProvider)
        .watchSessionsForExchange(exchange.exchangeId);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Active Exchange'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_outlined),
            tooltip: 'Open Chat',
            onPressed: _openChat,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: exchange.isCompleted
                              ? AppColors.successLight
                              : AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          exchange.isCompleted ? 'COMPLETED' : 'ACTIVE EXCHANGING',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: exchange.isCompleted
                                ? AppColors.success
                                : AppColors.primary,
                          ),
                        ),
                      ),
                      Text(
                        Formatters.formatDate(exchange.createdAt),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textMutedLight),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Partner Row
                  Row(
                    children: [
                      StudentAvatar(
                        imageUrl: partner.profileImage,
                        name: partner.fullName,
                        radius: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              partner.fullName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${partner.university} • ${partner.department}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CustomButton(
                        text: 'Chat',
                        icon: Icons.chat_bubble_outline,
                        height: 36,
                        onPressed: _openChat,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 12),

                  // Paired Skills
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'STUDENT 1 TEACHES:',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              exchange.studentOneSkill['skillName'] ?? '',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.swap_horiz, color: AppColors.primary),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'STUDENT 2 TEACHES:',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondaryDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              exchange.studentTwoSkill['skillName'] ?? '',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sessions Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Scheduled Sessions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Propose Session'),
                  onPressed: () {
                    ScheduleSessionDialog.show(
                      context,
                      exchangeId: exchange.exchangeId,
                      partnerId: partner.uid,
                      partnerName: partner.fullName,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Sessions Stream List
            StreamBuilder<List<SessionModel>>(
              stream: sessionsStream,
              builder: (context, snapshot) {
                final sessions = snapshot.data ?? [];

                if (sessions.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(Icons.event_available_outlined,
                              size: 36, color: AppColors.textMutedLight),
                          const SizedBox(height: 8),
                          const Text(
                            'No sessions arranged yet.',
                            style: TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                          ),
                          const SizedBox(height: 8),
                          CustomButton(
                            text: 'Propose First Session',
                            variant: ButtonVariant.outlined,
                            height: 36,
                            onPressed: () {
                              ScheduleSessionDialog.show(
                                context,
                                exchangeId: exchange.exchangeId,
                                partnerId: partner.uid,
                                partnerName: partner.fullName,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sessions.length,
                  separatorBuilder: (_, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    final isProposer = session.proposedBy == currentUserId;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      const Icon(Icons.calendar_today,
                                          size: 16, color: AppColors.primary),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          '${Formatters.formatShortDate(session.scheduledDate)} at ${session.startTime}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: session.isConfirmed
                                        ? AppColors.successLight
                                        : AppColors.warningLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    session.status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: session.isConfirmed
                                          ? AppColors.success
                                          : AppColors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Format: ${session.learningMethod} (${session.durationMinutes} mins)',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textSecondaryLight),
                            ),
                            if (session.meetingLink.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Link: ${session.meetingLink}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.primary),
                              ),
                            ],
                            if (session.meetingLocation.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Location: ${session.meetingLocation}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textSecondaryLight),
                              ),
                            ],
                            if (session.isProposed && !isProposer) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomButton(
                                      text: 'Decline',
                                      variant: ButtonVariant.outlined,
                                      height: 32,
                                      onPressed: () {
                                        ref
                                            .read(sessionRepositoryProvider)
                                            .rejectSession(
                                              sessionId: session.sessionId,
                                              partnerId: partner.uid,
                                              studentName: partner.fullName,
                                            );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CustomButton(
                                      text: 'Confirm',
                                      height: 32,
                                      icon: Icons.check,
                                      onPressed: () {
                                        ref
                                            .read(sessionRepositoryProvider)
                                            .confirmSession(
                                              sessionId: session.sessionId,
                                              partnerId: partner.uid,
                                              studentName: partner.fullName,
                                            );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 28),

            // Completion & Review Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Exchange Completion & Review',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    exchange.isCompleted
                        ? 'Both students have confirmed this exchange as completed! You can leave a review.'
                        : hasUserConfirmed
                            ? 'You confirmed completion. Waiting for ${partner.fullName} to confirm.'
                            : 'Finished your learning exchange? Confirm completion to unlock ratings and reviews.',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                  ),
                  const SizedBox(height: 14),

                  if (!exchange.isCompleted) ...[
                    CustomButton(
                      text: hasUserConfirmed
                          ? 'Waiting for Partner Confirmation'
                          : 'Mark Exchange as Completed',
                      variant: hasUserConfirmed ? ButtonVariant.outlined : ButtonVariant.primary,
                      icon: Icons.verified_outlined,
                      onPressed: hasUserConfirmed ? null : _handleConfirmCompletion,
                    ),
                  ] else ...[
                    CustomButton(
                      text: _hasReviewed ? 'Review Submitted ⭐' : 'Rate & Review Partner',
                      variant: _hasReviewed ? ButtonVariant.outlined : ButtonVariant.primary,
                      icon: Icons.star_outline,
                      onPressed: _hasReviewed
                          ? null
                          : () async {
                              await AddReviewDialog.show(
                                context,
                                exchangeId: exchange.exchangeId,
                                revieweeId: partner.uid,
                                revieweeName: partner.fullName,
                              );
                              await _loadExchange();
                            },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
