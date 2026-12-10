import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    this.userId,
    this.notifications = const [],
    this.isLoading = false,
  });

  final String? userId;
  final List<NotificationModel> notifications;
  final bool isLoading;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationsState copyWith({
    String? userId,
    bool clearUser = false,
    List<NotificationModel>? notifications,
    bool? isLoading,
  }) => NotificationsState(
    userId: clearUser ? null : (userId ?? this.userId),
    notifications: notifications ?? this.notifications,
    isLoading: isLoading ?? this.isLoading,
  );

  @override
  List<Object?> get props => [userId, notifications, isLoading];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationRepository _repository;

  Future<void> loadForUser(String? userId) async {
    if (userId == null || userId.trim().isEmpty) {
      emit(const NotificationsState());
      return;
    }
    emit(state.copyWith(userId: userId, isLoading: true));
    final items = await _repository.getNotifications(userId);
    emit(NotificationsState(userId: userId, notifications: items));
  }

  Future<void> ensureFirstLoginTips(String userId) async {
    final alreadySeeded = await _repository.hasSeededTips(userId);
    if (alreadySeeded) {
      await loadForUser(userId);
      return;
    }
    final now = DateTime.now();
    await _repository.addNotification(
      userId,
      NotificationModel(
        id: 'tip_upload_${now.millisecondsSinceEpoch}',
        title: 'Upload your first note',
        body: 'Share lecture slides, past papers, or solved notes with fellow NUML students.',
        type: AppNotificationType.tip,
        createdAt: now.subtract(const Duration(seconds: 2)),
      ),
    );
    await _repository.addNotification(
      userId,
      NotificationModel(
        id: 'tip_profile_${now.millisecondsSinceEpoch}',
        title: 'Complete your profile',
        body: 'Add a profile photo and verify your department and semester in Profile.',
        type: AppNotificationType.tip,
        createdAt: now.subtract(const Duration(seconds: 1)),
      ),
    );
    await _repository.markTipsSeeded(userId);
    await loadForUser(userId);
  }

  Future<void> addNotification({
    required String userId,
    required String title,
    required String body,
    required AppNotificationType type,
    String? noteId,
  }) async {
    final item = NotificationModel(
      id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      body: body,
      type: type,
      createdAt: DateTime.now(),
      noteId: noteId,
    );
    await _repository.addNotification(userId, item);
    if (state.userId?.toLowerCase() == userId.trim().toLowerCase() ||
        state.userId == null) {
      await loadForUser(userId);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final userId = state.userId;
    if (userId == null) return;
    await _repository.markAsRead(userId, notificationId);
    await loadForUser(userId);
  }

  Future<void> markAllAsRead() async {
    final userId = state.userId;
    if (userId == null) return;
    await _repository.markAllAsRead(userId);
    await loadForUser(userId);
  }

  Future<void> deleteNotification(String notificationId) async {
    final userId = state.userId;
    if (userId == null) return;
    await _repository.deleteNotification(userId, notificationId);
    await loadForUser(userId);
  }

  void clearForGuest() => emit(const NotificationsState());
}
