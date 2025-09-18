// services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final notificationService = NotificationService();

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
    InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(initSettings);
  }

  Future<void> showDemandeNotification(String nom, String type) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'demandes_channel',
      'Demandes de Service',
      importance: Importance.high,
    );

    const NotificationDetails notificationDetails =
    NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      1,
      'Nouvelle demande',
      '$nom a envoyé une demande de $type.',
      notificationDetails,
    );
  }
}