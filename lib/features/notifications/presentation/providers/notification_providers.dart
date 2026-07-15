import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/notification_item.dart';

class NotificationListNotifier extends StateNotifier<List<NotificationItem>> {
  NotificationListNotifier()
      : super([
          NotificationItem(
            id: const Uuid().v4(),
            title: 'Bienvenue sur TELA',
            subtitle: 'Vos notifications apparaîtront ici.',
            date: DateTime.now(),
          ),
          NotificationItem(
            id: const Uuid().v4(),
            title: 'Rendez-vous confirme',
            subtitle: 'Nouveau rappel ajouté pour un rendez-vous client.',
            date: DateTime.now().subtract(const Duration(hours: 3)),
          ),
        ]);

  void markAsRead(String id) {
    state = state
        .map((notification) => notification.id == id
            ? notification.copyWith(isRead: true)
            : notification)
        .toList();
  }

  void toggleRead(String id) {
    state = state
        .map((notification) => notification.id == id
            ? notification.copyWith(isRead: !notification.isRead)
            : notification)
        .toList();
  }

  void clearAll() {
    state = [];
  }

  void addNotification(String title, String subtitle) {
    state = [
      NotificationItem(
        id: const Uuid().v4(),
        title: title,
        subtitle: subtitle,
        date: DateTime.now(),
      ),
      ...state,
    ];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationListNotifier, List<NotificationItem>>(
  (ref) => NotificationListNotifier(),
);
