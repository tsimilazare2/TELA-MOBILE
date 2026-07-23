import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/compact_badge.dart';
import '../../../../core/widgets/compact_list_card.dart';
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
                return CompactListCard(
                  onTap: () {
                    ref.read(notificationsProvider.notifier).toggleRead(
                          notification.id,
                        );
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: (notification.isRead
                                ? Colors.grey
                                : theme.colorScheme.primary)
                            .withOpacity(0.12),
                        child: Icon(
                          notification.isRead
                              ? Icons.notifications_none_outlined
                              : Icons.notifications_active_outlined,
                          color: notification.isRead
                              ? Colors.grey
                              : theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    notification.title,
                                    style:
                                        theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                CompactBadge(
                                  label: notification.isRead ? 'Lue' : 'Nouvelle',
                                  icon: notification.isRead
                                      ? Icons.check_circle_outline
                                      : Icons.fiber_new_outlined,
                                  backgroundColor: notification.isRead
                                      ? Colors.grey.withOpacity(0.10)
                                      : Colors.blue.withOpacity(0.10),
                                  foregroundColor:
                                      notification.isRead ? Colors.grey : Colors.blue,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              notification.subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  'Notification',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: Icon(
                                    notification.isRead
                                        ? Icons.mark_email_unread_outlined
                                        : Icons.mark_email_read_outlined,
                                  ),
                                  tooltip:
                                      notification.isRead ? 'Marquer non lu' : 'Marquer lu',
                                  onPressed: () {
                                    ref
                                        .read(notificationsProvider.notifier)
                                        .toggleRead(notification.id);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
