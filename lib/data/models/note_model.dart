import 'package:equatable/equatable.dart';

/// Supported academic resource file formats.
enum NoteFileType {
  pdf('PDF'),
  pptx('PPTX'),
  docx('DOCX'),
  md('MD');

  const NoteFileType(this.label);
  final String label;

  static NoteFileType fromString(String value) {
    final lower = value.toLowerCase().replaceAll('.', '');
    return switch (lower) {
      'pdf' => NoteFileType.pdf,
      'ppt' || 'pptx' => NoteFileType.pptx,
      'doc' || 'docx' => NoteFileType.docx,
      'md' || 'txt' => NoteFileType.md,
      _ => NoteFileType.pdf,
    };
  }
}

/// Distinguishes study notes, past exam papers, and lecture slides.
enum NoteCategory {
  note('Notes'),
  pastPaper('Past Papers'),
  slides('Slides');

  const NoteCategory(this.label);
  final String label;

  static NoteCategory fromString(String value) {
    return NoteCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == value.toLowerCase(),
      orElse: () => NoteCategory.note,
    );
  }
}

/// Represents a single uploaded academic note or resource.
class NoteModel extends Equatable {
  const NoteModel({
    required this.id,
    required this.courseId,
    required this.semesterId,
    required this.courseCode,
    required this.title,
    required this.description,
    required this.fileName,
    required this.fileType,
    this.category = NoteCategory.note,
    required this.fileSizeLabel,
    required this.authorName,
    required this.uploadedAt,
    required this.previewContent,
    this.fileUrl = '',
    this.uploaderId,
    this.isUserUploaded = false,
    this.resourceType,
    this.year,
    this.department = '',
    this.subjectName = '',
  });

  final String id;
  final String courseId;
  final String semesterId;
  final String courseCode;
  final String title;
  final String description;
  final String fileName;
  final NoteFileType fileType;
  final NoteCategory category;
  final String fileSizeLabel;
  final String authorName;
  final DateTime uploadedAt;
  final String previewContent;
  final String fileUrl;
  final String? uploaderId;
  final bool isUserUploaded;
  final String? resourceType;
  final int? year;
  final String department;
  final String subjectName;

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      courseId: json['course_id'] as String,
      semesterId: json['semester_id'] as String,
      courseCode: json['course_code'] as String? ?? '',
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      fileName: json['file_name'] as String,
      fileType: NoteFileType.fromString(json['file_type'] as String? ?? 'pdf'),
      category: NoteCategory.fromString(json['category'] as String? ?? 'note'),
      fileSizeLabel: json['file_size_label'] as String? ?? '1.0 MB',
      authorName: json['author_name'] as String? ?? 'Faculty',
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
      previewContent: json['preview_content'] as String? ?? '',
      fileUrl: json['file_url'] as String? ?? '',
      uploaderId: json['uploader_id'] as String?,
      isUserUploaded: json['is_user_uploaded'] as bool? ?? false,
      resourceType: json['resource_type'] as String?,
      year: (json['year'] as num?)?.toInt(),
      department: json['department'] as String? ?? '',
      subjectName: json['subject_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'semester_id': semesterId,
      'course_code': courseCode,
      'title': title,
      'description': description,
      'file_name': fileName,
      'file_type': fileType.name,
      'category': category.name,
      'file_size_label': fileSizeLabel,
      'author_name': authorName,
      'uploaded_at': uploadedAt.toIso8601String(),
      'preview_content': previewContent,
      'file_url': fileUrl,
      'uploader_id': uploaderId,
      'is_user_uploaded': isUserUploaded,
      'resource_type': resourceType,
      'year': year,
      'department': department,
      'subject_name': subjectName,
    };
  }

  NoteModel copyWith({
    String? title,
    String? description,
    NoteCategory? category,
    String? resourceType,
    int? year,
    String? department,
    String? subjectName,
  }) => NoteModel(
    id: id,
    courseId: courseId,
    semesterId: semesterId,
    courseCode: courseCode,
    title: title ?? this.title,
    description: description ?? this.description,
    fileName: fileName,
    fileType: fileType,
    category: category ?? this.category,
    fileSizeLabel: fileSizeLabel,
    authorName: authorName,
    uploadedAt: uploadedAt,
    previewContent: previewContent,
    fileUrl: fileUrl,
    uploaderId: uploaderId,
    isUserUploaded: isUserUploaded,
    resourceType: resourceType ?? this.resourceType,
    year: year ?? this.year,
    department: department ?? this.department,
    subjectName: subjectName ?? this.subjectName,
  );

  @override
  List<Object?> get props => [
    id,
    courseId,
    semesterId,
    courseCode,
    title,
    description,
    fileName,
    fileType,
    category,
    fileSizeLabel,
    authorName,
    uploadedAt,
    previewContent,
    fileUrl,
    uploaderId,
    isUserUploaded,
    resourceType,
    year,
    department,
    subjectName,
  ];
}
