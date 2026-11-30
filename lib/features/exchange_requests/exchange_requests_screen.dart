import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/student_avatar.dart';
import '../../models/exchange_model.dart';
import '../../models/exchange_request_model.dart';

class ExchangeRequestsScreen extends ConsumerStatefulWidget {
  const ExchangeRequestsScreen({super.key});

  @override
  ConsumerState<ExchangeRequestsScreen> createState() =>
      _ExchangeRequestsScreenState();
}

class _ExchangeRequestsScreenState extends ConsumerState<ExchangeRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _acceptRequest(ExchangeRequestModel request) async {
    try {
      await ref.read(exchangeRepositoryProvider).acceptExchangeRequest(request);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Accepted request from ${request.senderName}! You can now chat and schedule sessions.',
            ),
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
    }
  }

  Future<void> _rejectRequest(ExchangeRequestModel request) async {
    try {
      await ref.read(exchangeRepositoryProvider).rejectExchangeRequest(request);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Declined request from ${request.senderName}.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _cancelRequest(String requestId) async {
    try {
      await ref.read(exchangeRepositoryProvider).cancelExchangeRequest(requestId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cancelled exchange request.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final incomingRequests = ref.watch(incomingRequestsProvider).value ?? [];
    final outgoingRequests = ref.watch(outgoingRequestsProvider).value ?? [];
    final activeExchanges = ref.watch(activeExchangesProvider).value ?? [];

    final pendingIncoming =
        incomingRequests.where((r) => r.isPending).toList();

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Skill Exchanges'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondaryLight,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'Incoming (${pendingIncoming.length})'),
            Tab(text: 'Active (${activeExchanges.length})'),
            Tab(text: 'Sent (${outgoingRequests.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Incoming Requests Tab
          _buildIncomingTab(pendingIncoming),

          // 2. Active Exchanges Tab
          _buildActiveExchangesTab(activeExchanges),

          // 3. Outgoing Sent Requests Tab
          _buildOutgoingTab(outgoingRequests),
        ],
      ),
    );
  }

  Widget _buildIncomingTab(List<ExchangeRequestModel> requests) {
    if (requests.isEmpty) {
      return const EmptyStateView(
        icon: Icons.inbox_outlined,
        title: 'No Pending Incoming Requests',
        message:
            'When other students discover your teaching skills and propose an exchange, their requests will appear here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      separatorBuilder: (_, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final request = requests[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StudentAvatar(
                      name: request.senderName,
                      radius: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.senderName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          Text(
                            '${request.senderUniversity} • ${Formatters.timeAgo(request.createdAt)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Exchange Match Pairing Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'THEY TEACH YOU:',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              request.offeredSkillName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.swap_horiz_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'YOU TEACH THEM:',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondaryDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              request.requestedSkillName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (request.message.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '"${request.message}"',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // Accept & Reject Buttons
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Decline',
                        variant: ButtonVariant.outlined,
                        height: 36,
                        onPressed: () => _rejectRequest(request),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomButton(
                        text: 'Accept Exchange',
                        variant: ButtonVariant.primary,
                        height: 36,
                        icon: Icons.check,
                        onPressed: () => _acceptRequest(request),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveExchangesTab(List<ExchangeModel> exchanges) {
    if (exchanges.isEmpty) {
      return EmptyStateView(
        icon: Icons.handshake_outlined,
        title: 'No Active Exchanges Yet',
        message:
            'When you accept an exchange request, your active collaboration and learning sessions will appear here.',
        actionText: 'Explore Students',
        onAction: () => context.go('/explore'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: exchanges.length,
      separatorBuilder: (_, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final exchange = exchanges[index];

        return Card(
          child: InkWell(
            onTap: () => context.push('/exchange/${exchange.exchangeId}'),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'ACTIVE EXCHANGE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                      Text(
                        'Started ${Formatters.formatShortDate(exchange.createdAt)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMutedLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SKILL 1',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              exchange.studentOneSkill['skillName'] ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                              'SKILL 2',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondaryDark,
                              ),
                            ),
                            Text(
                              exchange.studentTwoSkill['skillName'] ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Open Details Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: const [
                      Text(
                        'View Sessions & Chat',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 12, color: AppColors.primary),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOutgoingTab(List<ExchangeRequestModel> requests) {
    if (requests.isEmpty) {
      return const EmptyStateView(
        icon: Icons.outbox_outlined,
        title: 'No Sent Requests',
        message: 'Requests you send to other students will be tracked here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      separatorBuilder: (_, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final request = requests[index];

        Color statusColor;
        switch (request.status) {
          case 'accepted':
            statusColor = AppColors.success;
            break;
          case 'rejected':
            statusColor = AppColors.error;
            break;
          case 'cancelled':
            statusColor = AppColors.textMutedLight;
            break;
          default:
            statusColor = AppColors.warning;
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'To: ${request.receiverName}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        request.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Offered "${request.offeredSkillName}" for "${request.requestedSkillName}"',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.formatDateTime(request.createdAt),
                  style: const TextStyle(fontSize: 11, color: AppColors.textMutedLight),
                ),
                if (request.isPending) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _cancelRequest(request.requestId),
                      style: TextButton.styleFrom(foregroundColor: AppColors.error),
                      child: const Text('Cancel Request'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
