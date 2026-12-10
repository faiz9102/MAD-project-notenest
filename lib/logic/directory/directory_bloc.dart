import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/note_repository.dart';
import 'directory_event.dart';
import 'directory_state.dart';

class DirectoryBloc extends Bloc<DirectoryEvent, DirectoryState> {
  DirectoryBloc({required NoteRepository noteRepository})
    : _repository = noteRepository,
      super(const DirectoryState()) {
    on<LoadDirectoryHome>(_onLoadDirectoryHome);
    on<SelectSemester>(_onSelectSemester);
    on<SelectCourse>(_onSelectCourse);
    on<NavigateBackInDirectory>(_onNavigateBack);
    on<ResetDirectoryToRoot>(_onResetToRoot);
    on<FilterByFileType>(_onFilterByFileType);
    on<FilterByCategory>(_onFilterByCategory);
    on<FilterByDepartment>(_onFilterByDepartment);
    on<SearchNotes>(_onSearchNotes);
  }

  final NoteRepository _repository;

  Future<void> _onLoadDirectoryHome(
    LoadDirectoryHome event,
    Emitter<DirectoryState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final semesters = await _repository.getSemesters();
      final recentNotes = await _repository.getRecentNotes();
      emit(
        state.copyWith(
          semesters: semesters,
          recentNotes: recentNotes,
          isLoading: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load academic directory: $e',
        ),
      );
    }
  }

  Future<void> _onSelectSemester(
    SelectSemester event,
    Emitter<DirectoryState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedSemester: event.semester,
        clearSelectedCourse: true,
        clearFileTypeFilter: true,
        clearCategoryFilter: true,
        notes: const [],
        isLoading: true,
        clearError: true,
      ),
    );
    try {
      final courses = await _repository.getCoursesBySemester(event.semester.id);
      emit(state.copyWith(courses: courses, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load courses: $e',
        ),
      );
    }
  }

  Future<void> _onSelectCourse(
    SelectCourse event,
    Emitter<DirectoryState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedCourse: event.course,
        clearFileTypeFilter: true,
        clearCategoryFilter: true,
        isLoading: true,
        clearError: true,
      ),
    );
    try {
      final notes = await _repository.getNotesByCourse(event.course.id);
      emit(state.copyWith(notes: notes, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load notes: $e',
        ),
      );
    }
  }

  void _onNavigateBack(
    NavigateBackInDirectory event,
    Emitter<DirectoryState> emit,
  ) {
    if (state.selectedCourse != null) {
      emit(
        state.copyWith(
          clearSelectedCourse: true,
          clearFileTypeFilter: true,
          clearCategoryFilter: true,
          notes: const [],
        ),
      );
    } else if (state.selectedSemester != null) {
      emit(
        state.copyWith(
          clearSelectedSemester: true,
          clearSelectedCourse: true,
          clearFileTypeFilter: true,
          clearCategoryFilter: true,
          courses: const [],
          notes: const [],
        ),
      );
    }
  }

  void _onResetToRoot(
    ResetDirectoryToRoot event,
    Emitter<DirectoryState> emit,
  ) {
    emit(
      state.copyWith(
        clearSelectedSemester: true,
        clearSelectedCourse: true,
        clearFileTypeFilter: true,
        clearCategoryFilter: true,
        courses: const [],
        notes: const [],
      ),
    );
  }

  void _onFilterByFileType(
    FilterByFileType event,
    Emitter<DirectoryState> emit,
  ) {
    if (event.fileType == null) {
      emit(state.copyWith(clearFileTypeFilter: true));
    } else {
      emit(state.copyWith(activeFileTypeFilter: event.fileType));
    }
  }

  void _onFilterByCategory(
    FilterByCategory event,
    Emitter<DirectoryState> emit,
  ) {
    if (event.category == null) {
      emit(state.copyWith(clearCategoryFilter: true));
    } else {
      emit(state.copyWith(activeCategoryFilter: event.category));
    }
  }

  void _onFilterByDepartment(
    FilterByDepartment event,
    Emitter<DirectoryState> emit,
  ) {
    if (event.department == null || event.department!.isEmpty) {
      emit(state.copyWith(clearDepartmentFilter: true));
    } else {
      emit(state.copyWith(activeDepartmentFilter: event.department));
    }
  }

  Future<void> _onSearchNotes(
    SearchNotes event,
    Emitter<DirectoryState> emit,
  ) async {
    final trimmed = event.query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(searchQuery: '', searchResults: const []));
      return;
    }
    emit(state.copyWith(searchQuery: trimmed, isLoading: true));
    try {
      final results = await _repository.searchNotes(trimmed);
      emit(state.copyWith(searchResults: results, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: 'Search failed: $e'));
    }
  }
}
