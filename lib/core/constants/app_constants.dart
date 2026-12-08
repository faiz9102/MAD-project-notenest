/// Application-wide constants for NoteNest.
abstract final class AppConstants {
  static const String appName = 'NoteNest';
  static const String appTagline = 'Study smarter at NUML.';
  static const String allowedEmailDomain = 'numl.edu.pk';

  static const String savedNotesBox = 'saved_notes_box';
  static const String usersBox = 'users';
  static const String sessionBox = 'session';
  static const String settingsBox = 'settings';

  static const List<String> departments = [
    'Computer Science',
    'Software Engineering',
    'Information Technology',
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
