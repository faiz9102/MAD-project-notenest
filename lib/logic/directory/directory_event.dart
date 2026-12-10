import 'package:equatable/equatable.dart';

import '../../data/models/course_model.dart';
import '../../data/models/note_model.dart';
import '../../data/models/semester_model.dart';

abstract class DirectoryEvent extends Equatable {
  const DirectoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadDirectoryHome extends DirectoryEvent {
  const LoadDirectoryHome();
}

class SelectSemester extends DirectoryEvent {
  const SelectSemester(this.semester);

  final SemesterModel semester;

  @override
  List<Object?> get props => [semester];
}

class SelectCourse extends DirectoryEvent {
  const SelectCourse(this.course);

  final CourseModel course;

  @override
  List<Object?> get props => [course];
}

class NavigateBackInDirectory extends DirectoryEvent {
  const NavigateBackInDirectory();
}

class ResetDirectoryToRoot extends DirectoryEvent {
  const ResetDirectoryToRoot();
}

class FilterByFileType extends DirectoryEvent {
  const FilterByFileType(this.fileType);

  final NoteFileType? fileType;

  @override
  List<Object?> get props => [fileType];
}

class FilterByCategory extends DirectoryEvent {
  const FilterByCategory(this.category);

  final NoteCategory? category;

  @override
  List<Object?> get props => [category];
}

class FilterByDepartment extends DirectoryEvent {
  const FilterByDepartment(this.department);

  final String? department;

  @override
  List<Object?> get props => [department];
}

class SearchNotes extends DirectoryEvent {
  const SearchNotes(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
