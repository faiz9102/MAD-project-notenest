import 'package:equatable/equatable.dart';

import '../../data/models/course_model.dart';
import '../../data/models/note_model.dart';
import '../../data/models/semester_model.dart';

class DirectoryState extends Equatable {
  const DirectoryState({
    this.semesters = const [],
    this.recentNotes = const [],
    this.courses = const [],
    this.notes = const [],
    this.searchResults = const [],
    this.selectedSemester,
    this.selectedCourse,
    this.activeFileTypeFilter,
    this.searchQuery = '',
    this.isLoading = false,
    this.errorMessage,
  });

  final List<SemesterModel> semesters;
  final List<NoteModel> recentNotes;
  final List<CourseModel> courses;
  final List<NoteModel> notes;
  final List<NoteModel> searchResults;
  final SemesterModel? selectedSemester;
  final CourseModel? selectedCourse;
  final NoteFileType? activeFileTypeFilter;
  final String searchQuery;
  final bool isLoading;
  final String? errorMessage;

  List<NoteModel> get filteredNotes {
    if (activeFileTypeFilter == null) return notes;
    return notes.where((n) => n.fileType == activeFileTypeFilter).toList();
  }

  DirectoryState copyWith({
    List<SemesterModel>? semesters,
    List<NoteModel>? recentNotes,
    List<CourseModel>? courses,
    List<NoteModel>? notes,
    List<NoteModel>? searchResults,
    SemesterModel? selectedSemester,
    bool clearSelectedSemester = false,
    CourseModel? selectedCourse,
    bool clearSelectedCourse = false,
    NoteFileType? activeFileTypeFilter,
    bool clearFileTypeFilter = false,
    String? searchQuery,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DirectoryState(
      semesters: semesters ?? this.semesters,
      recentNotes: recentNotes ?? this.recentNotes,
      courses: courses ?? this.courses,
      notes: notes ?? this.notes,
      searchResults: searchResults ?? this.searchResults,
      selectedSemester: clearSelectedSemester
          ? null
          : (selectedSemester ?? this.selectedSemester),
      selectedCourse:
          clearSelectedCourse ? null : (selectedCourse ?? this.selectedCourse),
      activeFileTypeFilter: clearFileTypeFilter
          ? null
          : (activeFileTypeFilter ?? this.activeFileTypeFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        semesters,
        recentNotes,
        courses,
        notes,
        searchResults,
        selectedSemester,
        selectedCourse,
        activeFileTypeFilter,
        searchQuery,
        isLoading,
        errorMessage,
      ];
}
