import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../models/notification_model.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _getIconForType(String type) {
    switch (type) {
      case AppConstants.notifNewRequest:
      case AppConstants.notifRequestAccepted:
      case AppConstants.notifRequestRejected:
        return Icons.swap_horiz_rounded;
      case AppConstants.notifNewMessage:
        return Icons.chat_bubble_outline_rounded;
      case AppConstants.notifSessionProposed:
      case AppConstants.notifSessionConfirmed:
      case AppConstants.notifSessionRescheduled:
      case AppConstants.notifSessionCancelled:
        return Icons.event_available_outlined;
      case AppConstants.notifNewReview:
        return Icons.star_outline_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  void _handleTap(BuildContext context, NotificationModel notif, WidgetRef ref) {
    ref.read(notificationRepositoryProvider).markAsRead(notif.notificationId);

    switch (notif.type) {
      case AppConstants.notifNewRequest:
        context.go('/requests');
        break;
      case AppConstants.notifRequestAccepted:
      case AppConstants.notifExchangeCompleted:
        if (notif.relatedId.isNotEmpty) {
          context.push('/exchange/${notif.relatedId}');
        } else {
          context.go('/requests');
        }
        break;
      case AppConstants.notifNewMessage:
        if (notif.relatedId.isNotEmpty) {
          context.push('/chat/${notif.relatedId}');
        } else {
          context.go('/messages');
        }
        break;
      case AppConstants.notifSessionProposed:
      case AppConstants.notifSessionConfirmed:
      case AppConstants.notifSessionRescheduled:
      case AppConstants.notifSessionCancelled:
        context.go('/requests');
        break;
      case AppConstants.notifNewReview:
        context.go('/profile');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);
    final currentUserId = ref.watch(currentUserIdProvider) ?? '';

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(notificationRepositoryProvider).markAllAsRead(currentUserId);
            },
            child: const Text('Mark all as read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading notifications: $err')),
        data: (notifications) {
          if (notifications.isEmpty) {
            return const EmptyStateView(
              icon: Icons.notifications_none_outlined,
              title: 'All Caught Up!',
              message:
                  'You have no notifications right now. New exchange requests, chat messages, and session updates will appear here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: notifications.length,
            separatorBuilder: (_, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notif = notifications[index];
              final icon = _getIconForType(notif.type);

              return ListTile(
                tileColor: notif.isRead
                    ? Colors.transparent
                    : AppColors.primary.withValues(alpha: 0.05),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: notif.isRead
                        ? AppColors.borderLight.withValues(alpha: 0.5)
                        : AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: notif.isRead
                        ? AppColors.textSecondaryLight
                        : AppColors.primary,
                  ),
                ),
                title: Text(
                  notif.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.bold,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      notif.body,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.timeAgo(notif.createdAt),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textMutedLight,
                      ),
                    ),
                  ],
                ),
                onTap: () => _handleTap(context, notif, ref),
              );
            },
          );
        },
      ),
    );
  }
}
