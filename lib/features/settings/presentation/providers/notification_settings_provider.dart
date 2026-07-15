import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/services/local_auth_service.dart';

const notificationSoundOptions = <String>[
  'Standard',
  'Cloche',
  'Douce',
  'Haute',
];

class NotificationSoundNotifier extends StateNotifier<String> {
  NotificationSoundNotifier() : super(LocalAuthService.notificationSound);

  Future<void> setSound(String sound) async {
    await LocalAuthService.setNotificationSound(sound);
    state = sound;
  }
}

final notificationSoundProvider =
    StateNotifierProvider<NotificationSoundNotifier, String>(
  (ref) => NotificationSoundNotifier(),
);
