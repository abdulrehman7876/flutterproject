import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/student_avatar.dart';
import '../../models/user_model.dart';

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsProvider);
    final currentUserId = ref.watch(currentUserIdProvider) ?? '';

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Messages'),
      ),
      body: conversationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading messages: $err')),
        data: (conversations) {
          if (conversations.isEmpty) {
            return EmptyStateView(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'No Conversations Yet',
              message:
                  'Conversations automatically open when you accept an exchange request from another student.',
              actionText: 'Explore Students',
              onAction: () => context.go('/explore'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: conversations.length,
            separatorBuilder: (_, index) => const Divider(height: 1, indent: 72),
            itemBuilder: (context, index) {
              final conv = conversations[index];
              final partnerId = conv.getOtherParticipant(currentUserId);
              final unread = conv.getUnreadCountFor(currentUserId);

              return FutureBuilder<UserModel?>(
                future: ref.read(userRepositoryProvider).getUser(partnerId),
                builder: (context, snapshot) {
                  final partner = snapshot.data;
                  final partnerName = partner?.fullName ?? 'Student Partner';

                  return ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: StudentAvatar(
                      imageUrl: partner?.profileImage,
                      name: partnerName,
                      radius: 24,
                      showOnlineIndicator: true,
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            partnerName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight:
                                  unread > 0 ? FontWeight.bold : FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          Formatters.timeAgo(conv.lastMessageAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: unread > 0
                                ? AppColors.primary
                                : AppColors.textMutedLight,
                            fontWeight:
                                unread > 0 ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Row(
                      children: [
                        Expanded(
                          child: Text(
                            conv.lastMessage.isNotEmpty
                                ? conv.lastMessage
                                : 'Start the conversation...',
                            style: TextStyle(
                              fontSize: 13,
                              color: unread > 0
                                  ? AppColors.textPrimaryLight
                                  : AppColors.textSecondaryLight,
                              fontWeight:
                                  unread > 0 ? FontWeight.w600 : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (unread > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    onTap: () {
                      context.push('/chat/${conv.conversationId}');
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
