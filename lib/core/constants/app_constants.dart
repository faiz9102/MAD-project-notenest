/// Application-wide constants for NoteNest.
abstract final class AppConstants {
  static const String appName = 'NoteNest';
  static const String appTagline = 'Study smarter at NUML.';
  static const String allowedEmailDomain = 'numl.edu.pk';

  static const String savedNotesBox = 'saved_notes_box';
  static const String usersBox = 'users';
  static const String sessionBox = 'session';
  static const String settingsBox = 'settings';
  static const String notificationsBox = 'notifications';
  static const String filesBox = 'files';
  static const String userNotesBox = 'user_notes';

  /// When `false` (default), ThemeMode.system always renders the website-style
  /// mixed Light look (dark hero + white content) regardless of device brightness.
  /// Set to `true` to follow device brightness (light device -> mixed look,
  /// dark device -> fully dark look).
  static const bool systemThemeFollowsDevice = false;

  static const int maxUploadFileSizeBytes = 15 * 1024 * 1024;
  static const int maxAvatarSizeBytes = 3 * 1024 * 1024;
  static const List<String> allowedUploadExtensions = [
    'pdf',
    'ppt',
    'pptx',
    'doc',
    'docx',
    'txt',
    'md',
  ];

  static const List<String> departments = [
    'Computer Science',
    'Software Engineering',
    'Information Technology',
    'Mathematics',
    'English',
    'Management Sciences',
    'Mass Communication',
    'International Relations',
    'Psychology',
    'Education',
    'Other',
  ];

  static const List<int> semesters = [1, 2, 3, 4, 5, 6, 7, 8];

  static const List<String> campuses = [
    'Islamabad',
    'Rawalpindi',
    'Lahore',
    'Karachi',
    'Peshawar',
    'Quetta',
    'Faisalabad',
    'Multan',
    'Hyderabad',
    'Other',
  ];
}
