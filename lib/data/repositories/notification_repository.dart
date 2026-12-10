import 'package:hive/hive.dart';

import '../models/notification_model.dart';

/// Local Hive repository for user-scoped notifications.
class NotificationRepository {
  NotificationRepository({this.notificationsBox});

  final Box<dynamic>? notificationsBox;
  final Map<String, List<Map<String, Object?>>> _memoryStore = {};
  final Set<String> _memorySeededUsers = {};

  String _key(String userId) => 'items_${userId.trim().toLowerCase()}';
  String _seededKey(String userId) => 'seeded_${userId.trim().toLowerCase()}';

  Future<List<NotificationModel>> getNotifications(String userId) async {
    final key = _key(userId);
    final rawList = notificationsBox != null
        ? notificationsBox!.get(key)
        : _memoryStore[key];
    if (rawList is! List) return const [];
    final items = rawList
        .whereType<Map<dynamic, dynamic>>()
        .map(NotificationModel.fromMap)
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> _saveList(String userId, List<NotificationModel> items) async {
    final key = _key(userId);
    final serialized = items.map((item) => item.toMap()).toList();
    final box = notificationsBox;
    if (box != null) {
      await box.put(key, serialized);
      await box.flush();
    } else {
      _memoryStore[key] = serialized;
    }
  }

  Future<void> addNotification(String userId, NotificationModel item) async {
    final existing = await getNotifications(userId);
    final updated = [item, ...existing];
    await _saveList(userId, updated);
  }

  Future<void> markAsRead(String userId, String notificationId) async {
    final existing = await getNotifications(userId);
    final updated = existing
        .map(
          (item) =>
              item.id == notificationId ? item.copyWith(isRead: true) : item,
        )
        .toList();
    await _saveList(userId, updated);
  }

  Future<void> markAllAsRead(String userId) async {
    final existing = await getNotifications(userId);
    final updated = existing
        .map((item) => item.copyWith(isRead: true))
        .toList();
    await _saveList(userId, updated);
  }

  Future<void> deleteNotification(String userId, String notificationId) async {
    final existing = await getNotifications(userId);
    final updated = existing
        .where((item) => item.id != notificationId)
        .toList();
    await _saveList(userId, updated);
  }

  Future<bool> hasSeededTips(String userId) async {
    final sKey = _seededKey(userId);
    final box = notificationsBox;
    if (box != null) {
      return box.get(sKey) == true;
    }
    return _memorySeededUsers.contains(sKey);
  }

  Future<void> markTipsSeeded(String userId) async {
    final sKey = _seededKey(userId);
    final box = notificationsBox;
    if (box != null) {
      await box.put(sKey, true);
      await box.flush();
    } else {
      _memorySeededUsers.add(sKey);
    }
  }
}
