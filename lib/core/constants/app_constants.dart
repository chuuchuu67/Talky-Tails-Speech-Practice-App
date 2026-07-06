class AppConstants {
  // Role Constants
  static const String roleChild = 'child';
  static const String roleParent = 'parent';
  static const String roleTeacher = 'teacher';
  static const String roleTherapist = 'therapist';

  // Role Display Names
  static const Map<String, String> roleDisplayNames = {
    roleChild: 'Child',
    roleParent: 'Parent',
    roleTeacher: 'Teacher',
    roleTherapist: 'Speech Therapist',
  };

  // Role Descriptions
  static const Map<String, String> roleDescriptions = {
    roleChild: 'Practice pronunciation, complete exercises, and earn rewards',
    roleParent: 'Monitor your child\'s progress and view reports',
    roleTeacher: 'Manage learning activities and monitor student performance',
    roleTherapist: 'Review recordings, provide feedback, and manage progress',
  };

  // Collection Names
  static const String usersCollection = 'users';
  static const String childrenCollection = 'children';
  static const String parentsCollection = 'parents';
  static const String teachersCollection = 'teachers';
  static const String therapistsCollection = 'therapists';
  static const String activitiesCollection = 'activities';
  static const String modulesCollection = 'modules';
  static const String audioPronunciationCollection = 'audio_pronunciation';
  static const String voiceRecordingsCollection = 'voice_recordings';
  static const String progressCollection = 'progress';
  static const String badgesCollection = 'badges';
  static const String feedbackCollection = 'feedback';
  static const String reportsCollection = 'reports';

  // Shared Preferences Keys
  static const String prefUserRole = 'user_role';
  static const String prefRememberMe = 'remember_me';
  static const String prefUserEmail = 'user_email';
  static const String prefUserId = 'user_id';

  // App Strings
  static const String appName = 'Talky Tails';
  static const String appTagline = 'Speak with Confidence';
  static const String appVersion = '1.0.0';

  // Validation Limits
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxEmailLength = 100;
  static const int maxActivityNameLength = 100;
  static const int maxFeedbackLength = 1000;

  // Pagination
  static const int itemsPerPage = 20;

  // Timeouts
  static const Duration authTimeout = Duration(seconds: 30);
  static const Duration networkTimeout = Duration(seconds: 60);
}