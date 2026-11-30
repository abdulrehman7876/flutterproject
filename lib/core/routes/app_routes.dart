import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin/admin_moderation_screen.dart';
import '../../features/authentication/email_verification_screen.dart';
import '../../features/authentication/forgot_password_screen.dart';
import '../../features/authentication/login_screen.dart';
import '../../features/authentication/register_screen.dart';
import '../../features/exchange_requests/exchange_requests_screen.dart';
import '../../features/exchanges/exchange_detail_screen.dart';
import '../../features/explore/explore_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/main_shell.dart';
import '../../features/messaging/chat_screen.dart';
import '../../features/messaging/conversations_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/student_detail_screen.dart';
import '../../features/settings/blocked_users_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/skills/manage_skills_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _homeNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _exploreNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _requestsNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _messagesNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _profileNavigatorKey = GlobalKey<NavigatorState>();

/// App GoRouter Configuration
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    // Splash & Onboarding
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // Authentication
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/verify-email',
      builder: (context, state) => const EmailVerificationScreen(),
    ),

    // Main 5-Tab Shell
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(navigationShell: navigationShell);
      },
      branches: [
        // Tab 0: Home
        StatefulShellBranch(
          navigatorKey: _homeNavigatorKey,
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),

        // Tab 1: Explore
        StatefulShellBranch(
          navigatorKey: _exploreNavigatorKey,
          routes: [
            GoRoute(
              path: '/explore',
              builder: (context, state) {
                final skillQuery = state.uri.queryParameters['skill'];
                return ExploreScreen(initialSkillQuery: skillQuery);
              },
            ),
          ],
        ),

        // Tab 2: Requests
        StatefulShellBranch(
          navigatorKey: _requestsNavigatorKey,
          routes: [
            GoRoute(
              path: '/requests',
              builder: (context, state) => const ExchangeRequestsScreen(),
            ),
          ],
        ),

        // Tab 3: Messages
        StatefulShellBranch(
          navigatorKey: _messagesNavigatorKey,
          routes: [
            GoRoute(
              path: '/messages',
              builder: (context, state) => const ConversationsScreen(),
            ),
          ],
        ),

        // Tab 4: Profile
        StatefulShellBranch(
          navigatorKey: _profileNavigatorKey,
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // Deep Sub-Routes
    GoRoute(
      path: '/student/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final studentId = state.pathParameters['id']!;
        return StudentDetailScreen(studentId: studentId);
      },
    ),
    GoRoute(
      path: '/manage-skills',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ManageSkillsScreen(),
    ),
    GoRoute(
      path: '/edit-profile',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/chat/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final conversationId = state.pathParameters['id']!;
        return ChatScreen(conversationId: conversationId);
      },
    ),
    GoRoute(
      path: '/exchange/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final exchangeId = state.pathParameters['id']!;
        return ExchangeDetailScreen(exchangeId: exchangeId);
      },
    ),
    GoRoute(
      path: '/notifications',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SettingsScreen(),
      routes: [
        GoRoute(
          path: 'blocked-users',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const BlockedUsersScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/admin/moderation',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AdminModerationScreen(),
    ),
  ],
);
