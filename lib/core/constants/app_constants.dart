/// Application Constants for SkillBridge
class AppConstants {
  AppConstants._();

  static const String appName = 'SkillBridge';
  static const String appTagline = 'Share Skills. Learn Together.';
  static const String appVersion = '1.0.0';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String skillsCollection = 'skills';
  static const String exchangeRequestsCollection = 'exchangeRequests';
  static const String exchangesCollection = 'exchanges';
  static const String conversationsCollection = 'conversations';
  static const String messagesSubcollection = 'messages';
  static const String sessionsCollection = 'sessions';
  static const String notificationsCollection = 'notifications';
  static const String reviewsCollection = 'reviews';
  static const String reportsCollection = 'reports';
  static const String blockedUsersCollection = 'blockedUsers';

  // Skill Categories
  static const List<String> skillCategories = [
    'Programming',
    'Web Development',
    'Mobile Development',
    'Graphic Design',
    'UI/UX Design',
    'Video Editing',
    'Photography',
    'Digital Marketing',
    'Data Science',
    'Artificial Intelligence',
    'Communication Skills',
    'Business Skills',
    'Other',
  ];

  // Proficiency Levels
  static const List<String> proficiencyLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  // Preferred Learning Methods
  static const List<String> learningMethods = [
    'Online',
    'In-Person',
    'Both',
  ];

  // Availability Options
  static const List<String> availabilityOptions = [
    'Flexible',
    'Weekdays Morning',
    'Weekdays Afternoon',
    'Weekdays Evening',
    'Weekends',
  ];

  // Request Statuses
  static const String requestPending = 'pending';
  static const String requestAccepted = 'accepted';
  static const String requestRejected = 'rejected';
  static const String requestCancelled = 'cancelled';
  static const String requestCompleted = 'completed';

  // Exchange Statuses
  static const String exchangeActive = 'active';
  static const String exchangeCompleted = 'completed';
  static const String exchangeCancelled = 'cancelled';

  // Session Statuses
  static const String sessionProposed = 'proposed';
  static const String sessionConfirmed = 'confirmed';
  static const String sessionRejected = 'rejected';
  static const String sessionCancelled = 'cancelled';
  static const String sessionCompleted = 'completed';

  // Notification Types
  static const String notifNewRequest = 'new_request';
  static const String notifRequestAccepted = 'request_accepted';
  static const String notifRequestRejected = 'request_rejected';
  static const String notifRequestCancelled = 'request_cancelled';
  static const String notifNewMessage = 'new_message';
  static const String notifSessionProposed = 'session_proposed';
  static const String notifSessionConfirmed = 'session_confirmed';
  static const String notifSessionRescheduled = 'session_rescheduled';
  static const String notifSessionCancelled = 'session_cancelled';
  static const String notifExchangeCompleted = 'exchange_completed';
  static const String notifNewReview = 'new_review';

  // Report Reasons
  static const List<String> reportReasons = [
    'Inappropriate Profile or Photos',
    'Harassment or Abusive Behavior',
    'Spam or Commercial Solicitation',
    'Academic Dishonesty',
    'No-show / Fake Exchange',
    'Other Safety Concern',
  ];

  // User Roles
  static const String roleStudent = 'student';
  static const String roleAdmin = 'admin';
}
