import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'i_notification_service.dart';

/// Background (and terminated-state) message entry point. Must be a top-level
/// function. Messages with a `notification` payload are shown by the system
/// tray automatically; this runs for any extra handling of data messages.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationService implements INotificationService {
  NotificationService({
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localPlugin,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _local = localPlugin ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  bool _initialized = false;

  static const _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'Notifications',
    description: 'Push notifications',
    importance: Importance.high,
  );

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // iOS shows foreground notifications natively; Android needs a local one.
    await _messaging.setForegroundNotificationPresentationOptions(
        alert: true, badge: true, sound: true);

    _foregroundSub = FirebaseMessaging.onMessage.listen(_showForeground);
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _local.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  @override
  Future<String?> getToken() async {
    final registered = _messaging.onRegistered.first;
    await _messaging.register();
    return registered.timeout(
      const Duration(seconds: 10),
      onTimeout: () => '',
    ).then((id) => id.isEmpty ? null : id);
  }

  @override
  Stream<String> get onTokenRefresh => _messaging.onRegistered;

  @override
  Future<void> dispose() async {
    await _foregroundSub?.cancel();
    _foregroundSub = null;
    _initialized = false;
    await _messaging.unregister();
  }
}
