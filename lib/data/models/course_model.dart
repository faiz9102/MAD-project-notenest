import 'package:equatable/equatable.dart';

/// Represents an academic course/subject belonging to a semester.
class CourseModel extends Equatable {
  const CourseModel({
    required this.id,
    required this.semesterId,
    required this.code,
    required this.name,
    required this.department,
    this.noteCount = 0,
  });

  final String id;
  final String semesterId;
  final String code;
  final String name;
  final String department;
  final int noteCount;

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as String,
      semesterId: json['semester_id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      department: json['department'] as String? ?? 'General',
      noteCount: json['note_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'semester_id': semesterId,
      'code': code,
      'name': name,
      'department': department,
      'note_count': noteCount,
    };
  }

  @override
  List<Object?> get props => [
    id,
    semesterId,
    code,
    name,
    department,
    noteCount,
  ];
}
