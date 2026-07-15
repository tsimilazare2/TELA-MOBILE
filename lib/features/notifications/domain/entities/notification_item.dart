class NotificationItem {
  final String id;
  final String title;
  final String subtitle;
  final DateTime date;
  final bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    this.isRead = false,
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    DateTime? date,
    bool? isRead,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      date: date ?? this.date,
      isRead: isRead ?? this.isRead,
    );
  }
}
