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
    this.activeCategoryFilter,
    this.activeDepartmentFilter,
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
  final NoteCategory? activeCategoryFilter;
  final String? activeDepartmentFilter;
  final String searchQuery;
  final bool isLoading;
  final String? errorMessage;

  List<CourseModel> get filteredCourses {
    if (activeDepartmentFilter == null) return courses;
    final target = activeDepartmentFilter!.toLowerCase();
    return courses.where((c) => c.department.toLowerCase() == target).toList();
  }

  List<NoteModel> get filteredNotes {
    return notes.where((n) {
      final matchesType =
          activeFileTypeFilter == null || n.fileType == activeFileTypeFilter;
      final matchesCategory =
          activeCategoryFilter == null || n.category == activeCategoryFilter;
      final matchesDept =
          activeDepartmentFilter == null ||
          n.department.toLowerCase() == activeDepartmentFilter!.toLowerCase();
      return matchesType && matchesCategory && matchesDept;
    }).toList();
  }

  List<NoteModel> get filteredRecentNotes => _applyFilters(recentNotes);

  List<NoteModel> get filteredSearchResults => _applyFilters(searchResults);

  List<NoteModel> _applyFilters(List<NoteModel> source) {
    return source.where((n) {
      final matchesCategory =
          activeCategoryFilter == null || n.category == activeCategoryFilter;
      final matchesDept =
          activeDepartmentFilter == null ||
          n.department.toLowerCase() == activeDepartmentFilter!.toLowerCase();
      return matchesCategory && matchesDept;
    }).toList();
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
    NoteCategory? activeCategoryFilter,
    bool clearCategoryFilter = false,
    String? activeDepartmentFilter,
    bool clearDepartmentFilter = false,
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
      selectedCourse: clearSelectedCourse
          ? null
          : (selectedCourse ?? this.selectedCourse),
      activeFileTypeFilter: clearFileTypeFilter
          ? null
          : (activeFileTypeFilter ?? this.activeFileTypeFilter),
      activeCategoryFilter: clearCategoryFilter
          ? null
          : (activeCategoryFilter ?? this.activeCategoryFilter),
      activeDepartmentFilter: clearDepartmentFilter
          ? null
          : (activeDepartmentFilter ?? this.activeDepartmentFilter),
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
    activeCategoryFilter,
    activeDepartmentFilter,
    searchQuery,
    isLoading,
    errorMessage,
  ];
}
