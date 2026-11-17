import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:music_player/utils/permission_utils.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final notificationsPlugin = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;

  static Future<void> initialize() async {
    if (_isInitialized) return;    

    const androidInitializationSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(android: androidInitializationSettings);

    await notificationsPlugin.initialize(settings: initializationSettings);
    _isInitialized = true;
  }

  static Future<void> showNotification(int id, String title, String body) async {
    if (!await PermissionUtils.requestPermission(Permission.notification)) {
      throw Exception('No notification permission');
    }
    
    return notificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _getNotificationDetails(),
    );
  }

  static NotificationDetails _getNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'music_player',
        'Music player',
        importance: Importance.max,
        showWhen: false, 
      ),
    );
  }
}