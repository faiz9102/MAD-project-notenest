import 'package:equatable/equatable.dart';

/// Represents an academic semester in the directory.
class SemesterModel extends Equatable {
  const SemesterModel({
    required this.id,
    required this.number,
    required this.description,
    this.courseCount = 0,
  });

  final String id;
  final int number;
  final String description;
  final int courseCount;

  String get displayLabel => 'Semester $number';

  factory SemesterModel.fromJson(Map<String, dynamic> json) {
    return SemesterModel(
      id: json['id'] as String,
      number: json['number'] as int,
      description: json['description'] as String? ?? '',
      courseCount: json['course_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'description': description,
      'course_count': courseCount,
    };
  }

  @override
  List<Object?> get props => [id, number, description, courseCount];
}
