import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../models/report_model.dart';
import '../../models/user_model.dart';

class AdminModerationScreen extends ConsumerWidget {
  const AdminModerationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).value;

    if (currentUser == null || !currentUser.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(
          child: Text('Only verified platform administrators can access moderation.'),
        ),
      );
    }

    final reportsStream = ref.watch(moderationRepositoryProvider).watchReports();

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Community Moderation Console'),
      ),
      body: StreamBuilder<List<ReportModel>>(
        stream: reportsStream,
        builder: (context, snapshot) {
          final reports = snapshot.data ?? [];

          if (reports.isEmpty) {
            return const EmptyStateView(
              icon: Icons.verified_user_outlined,
              title: 'No Pending Reports',
              message: 'Community is clean! No abuse or rule violation reports filed.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: reports.length,
            separatorBuilder: (_, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final report = reports[index];

              return FutureBuilder<UserModel?>(
                future:
                    ref.read(userRepositoryProvider).getUser(report.reportedUserId),
                builder: (context, userSnap) {
                  final reportedUser = userSnap.data;
                  final userName = reportedUser?.fullName ?? 'Unknown User';
                  final isSuspended = !(reportedUser?.isActive ?? true);

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.errorLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  report.reason.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                              Text(
                                Formatters.formatDate(report.createdAt),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMutedLight,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          Text(
                            'Reported Student: $userName',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'University: ${reportedUser?.university ?? "N/A"} (${reportedUser?.email ?? "N/A"})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                          if (report.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '"${report.description}"',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),

                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  text: 'Dismiss',
                                  variant: ButtonVariant.outlined,
                                  height: 34,
                                  onPressed: () {
                                    ref
                                        .read(moderationRepositoryProvider)
                                        .updateReportStatus(
                                          report.reportId,
                                          'dismissed',
                                        );
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: CustomButton(
                                  text: isSuspended ? 'Reactivate' : 'Suspend Account',
                                  variant: isSuspended
                                      ? ButtonVariant.primary
                                      : ButtonVariant.danger,
                                  height: 34,
                                  onPressed: () async {
                                    await ref
                                        .read(moderationRepositoryProvider)
                                        .suspendUser(
                                          report.reportedUserId,
                                          !isSuspended,
                                        );
                                    await ref
                                        .read(moderationRepositoryProvider)
                                        .updateReportStatus(
                                          report.reportId,
                                          'resolved',
                                        );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isSuspended
                                                ? 'Account reactivated.'
                                                : 'Account suspended.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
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
            },
          );
        },
      ),
    );
  }
}
