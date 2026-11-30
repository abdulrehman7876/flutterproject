import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../models/report_model.dart';
import '../../models/user_model.dart';

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider) ?? '';
    final blockedStream = ref
        .watch(moderationRepositoryProvider)
        .watchBlockedUsers(currentUserId);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Blocked Students'),
      ),
      body: StreamBuilder<List<BlockedUserModel>>(
        stream: blockedStream,
        builder: (context, snapshot) {
          final blockedList = snapshot.data ?? [];

          if (blockedList.isEmpty) {
            return const EmptyStateView(
              icon: Icons.block,
              title: 'No Blocked Students',
              message:
                  'Students you block will not be able to view your profile, send requests, or message you.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: blockedList.length,
            separatorBuilder: (_, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final blocked = blockedList[index];

              return FutureBuilder<UserModel?>(
                future:
                    ref.read(userRepositoryProvider).getUser(blocked.blockedUserId),
                builder: (context, userSnap) {
                  final name = userSnap.data?.fullName ?? 'Blocked User';
                  final uni = userSnap.data?.university ?? '';

                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.borderLight,
                        child: Icon(Icons.person_off_outlined,
                            color: AppColors.textSecondaryLight),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      subtitle: uni.isNotEmpty ? Text(uni, style: const TextStyle(fontSize: 12)) : null,
                      trailing: TextButton(
                        onPressed: () async {
                          await ref
                              .read(moderationRepositoryProvider)
                              .unblockUser(currentUserId, blocked.blockedUserId);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Unblocked $name.')),
                            );
                          }
                        },
                        child: const Text('Unblock'),
                      ),
                    ),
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
