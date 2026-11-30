import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/conversation_model.dart';
import '../../models/exchange_model.dart';
import '../../models/exchange_request_model.dart';
import '../../models/notification_model.dart';
import '../../models/skill_model.dart';
import '../../models/user_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/exchange_repository.dart';
import '../../repositories/messaging_repository.dart';
import '../../repositories/moderation_repository.dart';
import '../../repositories/notification_repository.dart';
import '../../repositories/review_repository.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/skill_repository.dart';
import '../../repositories/user_repository.dart';
import '../services/matching_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

// -------------------------------------------------------------
// Repository Singletons
// -------------------------------------------------------------
final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());
final userRepositoryProvider = Provider<UserRepository>((ref) => UserRepository());
final skillRepositoryProvider = Provider<SkillRepository>((ref) => SkillRepository());
final exchangeRepositoryProvider = Provider<ExchangeRepository>((ref) => ExchangeRepository());
final messagingRepositoryProvider = Provider<MessagingRepository>((ref) => MessagingRepository());
final sessionRepositoryProvider = Provider<SessionRepository>((ref) => SessionRepository());
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) => NotificationRepository());
final reviewRepositoryProvider = Provider<ReviewRepository>((ref) => ReviewRepository());
final moderationRepositoryProvider = Provider<ModerationRepository>((ref) => ModerationRepository());
final storageServiceProvider = Provider<StorageService>((ref) => StorageService());
final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());

// -------------------------------------------------------------
// Auth & Current User Providers
// -------------------------------------------------------------
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).value?.uid;
});

final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

// -------------------------------------------------------------
// Student & Skill Data Streams
// -------------------------------------------------------------
final allStudentsProvider = StreamProvider<List<UserModel>>((ref) {
  final currentUid = ref.watch(currentUserIdProvider);
  return ref.watch(userRepositoryProvider).watchAllStudents(excludeUid: currentUid);
});

final allSkillsProvider = StreamProvider<List<SkillModel>>((ref) {
  return ref.watch(skillRepositoryProvider).watchAllSkills();
});

final currentUserSkillsProvider = StreamProvider<List<SkillModel>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);
  return ref.watch(skillRepositoryProvider).watchUserSkills(uid);
});

final currentUserTeachingSkillsProvider = Provider<List<SkillModel>>((ref) {
  final skillsAsync = ref.watch(currentUserSkillsProvider);
  return skillsAsync.maybeWhen(
    data: (skills) => skills.where((s) => s.isTeaching).toList(),
    orElse: () => [],
  );
});

final currentUserLearningSkillsProvider = Provider<List<SkillModel>>((ref) {
  final skillsAsync = ref.watch(currentUserSkillsProvider);
  return skillsAsync.maybeWhen(
    data: (skills) => skills.where((s) => s.isLearning).toList(),
    orElse: () => [],
  );
});

final popularSkillsProvider = FutureProvider<List<String>>((ref) async {
  return ref.watch(skillRepositoryProvider).getPopularSkills();
});

// -------------------------------------------------------------
// Algorithmic Match Recommendations Provider
// -------------------------------------------------------------
final recommendedMatchesProvider = Provider<List<StudentMatchResult>>((ref) {
  final currentUser = ref.watch(currentUserProvider).value;
  if (currentUser == null) return [];

  final teaching = ref.watch(currentUserTeachingSkillsProvider);
  final learning = ref.watch(currentUserLearningSkillsProvider);
  final allStudents = ref.watch(allStudentsProvider).value ?? [];
  final allSkills = ref.watch(allSkillsProvider).value ?? [];

  return MatchingService.calculateMatches(
    currentUser: currentUser,
    currentUserTeachingSkills: teaching,
    currentUserLearningSkills: learning,
    candidateStudents: allStudents,
    allSkills: allSkills,
  );
});

// -------------------------------------------------------------
// Exchange Requests & Exchanges Providers
// -------------------------------------------------------------
final incomingRequestsProvider = StreamProvider<List<ExchangeRequestModel>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);
  return ref.watch(exchangeRepositoryProvider).watchIncomingRequests(uid);
});

final outgoingRequestsProvider = StreamProvider<List<ExchangeRequestModel>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);
  return ref.watch(exchangeRepositoryProvider).watchOutgoingRequests(uid);
});

final activeExchangesProvider = StreamProvider<List<ExchangeModel>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);
  return ref.watch(exchangeRepositoryProvider).watchActiveExchanges(uid);
});

final completedExchangesProvider = StreamProvider<List<ExchangeModel>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);
  return ref.watch(exchangeRepositoryProvider).watchCompletedExchanges(uid);
});

// -------------------------------------------------------------
// Messaging & Notification Streams
// -------------------------------------------------------------
final conversationsProvider = StreamProvider<List<ConversationModel>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);
  return ref.watch(messagingRepositoryProvider).watchConversations(uid);
});

final unreadMessagesCountProvider = Provider<int>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return 0;
  final convs = ref.watch(conversationsProvider).value ?? [];
  int total = 0;
  for (final c in convs) {
    total += c.getUnreadCountFor(uid);
  }
  return total;
});

final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);
  return ref.watch(notificationRepositoryProvider).watchNotifications(uid);
});

final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(0);
  return ref.watch(notificationRepositoryProvider).watchUnreadCount(uid);
});
