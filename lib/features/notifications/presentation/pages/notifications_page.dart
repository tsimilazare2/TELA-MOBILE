import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_email_read),
            tooltip: 'Marquer tout lu',
            onPressed: () {
              final notifier = ref.read(notificationsProvider.notifier);
              for (final item in notifications) {
                notifier.markAsRead(item.id);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Vider',
            onPressed: notifications.isEmpty
                ? null
                : () {
                    ref.read(notificationsProvider.notifier).clearAll();
                  },
          ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Text(
                'Aucune notification pour le moment.',
                style: theme.textTheme.titleMedium,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return Card(
                  elevation: 1,
                  child: ListTile(
                    leading: Icon(
                      notification.isRead
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                    ),
                    title: Text(notification.title),
                    subtitle: Text(notification.subtitle),
                    trailing: IconButton(
                      icon: Icon(
                        notification.isRead
                            ? Icons.check_circle_outline
                            : Icons.circle_notifications,
                      ),
                      tooltip: notification.isRead ? 'Non lu' : 'Lu',
                      onPressed: () {
                        ref
                            .read(notificationsProvider.notifier)
                            .toggleRead(notification.id);
                      },
                    ),
                    isThreeLine: true,
                    dense: false,
                    subtitleTextStyle: theme.textTheme.bodyMedium,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
