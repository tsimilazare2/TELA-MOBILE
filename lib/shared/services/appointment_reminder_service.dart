import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../features/rendezvous/domain/entities/rendezvous.dart';

class AppointmentReminderService {
  AppointmentReminderService._();

  static final AppointmentReminderService instance =
      AppointmentReminderService._();

  static const List<int> supportedReminderDays = <int>[7, 3, 2, 1];
  static const String _channelId = 'rendezvous_reminders';
  static const String _channelName = 'Rappels de rendez-vous';
  static const String _channelDescription =
      'Rappels automatiques pour les rendez-vous clients.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
      linux: LinuxInitializationSettings(defaultActionName: 'Ouvrir'),
      windows: WindowsInitializationSettings(
        appName: 'TELA',
        appUserModelId: 'com.example.tela',
        guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991bb',
      ),
    );

    await _plugin.initialize(settings: settings);
    tz.initializeTimeZones();
    await _configureLocalTimeZone();
    _initialized = true;
  }

  Future<void> syncAllRendezVousReminders(
    Iterable<RendezVous> rendezVousList,
  ) async {
    await initialize();
    if (!_supportsReminderScheduling) {
      return;
    }
    await _plugin.cancelAll();

    final upcomingWithReminders = rendezVousList.where(
      (rendezVous) =>
          rendezVous.reminderDaysBefore.isNotEmpty &&
          rendezVous.dateHeure.isAfter(DateTime.now()),
    );

    if (upcomingWithReminders.isEmpty) {
      return;
    }

    final permissionsGranted = await _requestPermissionsIfNeeded();
    if (!permissionsGranted) {
      debugPrint('Notifications permission not granted, skipping reminders.');
      return;
    }

    for (final rendezVous in upcomingWithReminders) {
      await _scheduleRendezVousReminders(rendezVous);
    }
  }

  Future<void> _configureLocalTimeZone() async {
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
    } catch (error) {
      debugPrint('Unable to resolve local timezone: $error');
    }
  }

  Future<bool> _requestPermissionsIfNeeded() async {
    var notificationsGranted = true;

    final androidImplementation = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      final androidGranted =
          await androidImplementation.requestNotificationsPermission();
      notificationsGranted = androidGranted ?? notificationsGranted;
      await androidImplementation.requestExactAlarmsPermission();
    }

    final iosImplementation = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosImplementation != null) {
      final iosGranted = await iosImplementation.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      notificationsGranted = iosGranted ?? notificationsGranted;
    }

    final macosImplementation = _plugin.resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin>();
    if (macosImplementation != null) {
      final macosGranted = await macosImplementation.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      notificationsGranted = macosGranted ?? notificationsGranted;
    }

    return notificationsGranted;
  }

  Future<void> _scheduleRendezVousReminders(RendezVous rendezVous) async {
    final now = tz.TZDateTime.now(tz.local);
    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound('notification_sound'),
        enableVibration: true,
        playSound: true,
      ),
      iOS: DarwinNotificationDetails(
        sound: 'notification_sound.aiff',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final reminderDates = _buildReminderDates(rendezVous);
    for (final entry in reminderDates.entries) {
      if (entry.value.isBefore(now)) {
        continue;
      }

      await _plugin.zonedSchedule(
        id: _notificationId(rendezVous.id, entry.key),
        title: _titleFor(entry.key),
        body: _bodyFor(rendezVous),
        scheduledDate: entry.value,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: rendezVous.id,
      );
    }
  }

  Map<int, tz.TZDateTime> _buildReminderDates(RendezVous rendezVous) {
    final reminderHour = rendezVous.reminderHour ?? rendezVous.dateHeure.hour;
    final reminderMinute =
        rendezVous.reminderMinute ?? rendezVous.dateHeure.minute;
    final uniqueDays = SplayTreeSet<int>.from(
      rendezVous.reminderDaysBefore.where((days) => days > 0),
    );

    return <int, tz.TZDateTime>{
      for (final daysBefore in uniqueDays)
        daysBefore: tz.TZDateTime.from(
          DateTime(
            rendezVous.dateHeure.year,
            rendezVous.dateHeure.month,
            rendezVous.dateHeure.day - daysBefore,
            reminderHour,
            reminderMinute,
          ),
          tz.local,
        ),
    };
  }

  int _notificationId(String rendezVousId, int daysBefore) {
    final normalized = rendezVousId.replaceAll('-', '');
    final prefix =
        normalized.length >= 7 ? normalized.substring(0, 7) : normalized;
    final baseId = int.tryParse(prefix, radix: 16) ??
        normalized.codeUnits.fold<int>(0, (sum, code) => sum + code);
    return (baseId % 10000000) * 10 + daysBefore;
  }

  String _titleFor(int daysBefore) {
    if (daysBefore == 7) {
      return 'Rendez-vous dans 1 semaine';
    }
    if (daysBefore == 1) {
      return 'Rendez-vous demain';
    }
    return 'Rendez-vous dans $daysBefore jours';
  }

  String _bodyFor(RendezVous rendezVous) {
    final date = rendezVous.dateHeure;
    final formattedDate =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    final formattedTime =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return '${rendezVous.clientNom} - ${rendezVous.description} le $formattedDate a $formattedTime';
  }

  bool get _supportsReminderScheduling {
    if (kIsWeb) {
      return false;
    }

    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }
}
