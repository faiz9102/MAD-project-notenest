import 'package:equatable/equatable.dart';

enum AppNotificationType {
  welcome,
  upload,
  profile,
  password,
  tip,
  info;

  static AppNotificationType fromString(String? value) {
    return AppNotificationType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => AppNotificationType.info,
    );
  }
}

class NotificationModel extends Equatable {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.noteId,
  });

  final String id;
  final String title;
  final String body;
  final AppNotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? noteId;

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
    id: id,
    title: title,
    body: body,
    type: type,
    createdAt: createdAt,
    isRead: isRead ?? this.isRead,
    noteId: noteId,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'type': type.name,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead,
    'noteId': noteId,
  };

  factory NotificationModel.fromMap(Map<dynamic, dynamic> map) =>
      NotificationModel(
        id: map['id'] as String,
        title: map['title'] as String,
        body: map['body'] as String,
        type: AppNotificationType.fromString(map['type'] as String?),
        createdAt: DateTime.parse(map['createdAt'] as String),
        isRead: map['isRead'] as bool? ?? false,
        noteId: map['noteId'] as String?,
      );

  @override
  List<Object?> get props => [id, title, body, type, createdAt, isRead, noteId];
}
