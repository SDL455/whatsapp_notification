import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Background handler for Firebase Cloud Messaging
/// This is called when a message is received while the app is in the background or terminated
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🔔 Background message received: ${message.messageId}');

  // Initialize Firebase if needed
  try {
    await Firebase.initializeApp();
    print('✅ Firebase initialized in background handler');
  } catch (e) {
    print('⚠️ Firebase already initialized: $e');
  }

  // Initialize AwesomeNotifications if not already initialized
  try {
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: 'chat_channel',
          channelName: 'Chat Notifications',
          channelDescription: 'ການແຈ້ງເຕືອນຂໍ້ຄວາມໃຫມ່',
          importance: NotificationImportance.High,
          defaultPrivacy: NotificationPrivacy.Private,
          playSound: true,
          enableVibration: true,
          defaultRingtoneType: DefaultRingtoneType.Notification,
        )
      ],
    );
    print('✅ AwesomeNotifications initialized in background handler');
  } catch (e) {
    print('⚠️ AwesomeNotifications already initialized: $e');
  }

  // Extract notification data from the message
  final data = message.data;
  print('📦 Message data: $data');

  final title = data['title'] ?? 'ຂໍ້ຄວາມໃຫມ່';
  final body = data['body'] ?? '';
  final fromUid = data['fromUid'] ?? '';
  final senderName = data['senderName'] ?? 'ຜູ້ໃຊ້';
  final type = data['type'] ?? '';

  print('📱 Creating notification: $title - $body');

  // Show notification with sound
  try {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: 'chat_channel',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Messaging,
        payload: {
          'fromUid': fromUid,
          'senderName': senderName,
          'type': type,
        },
        category: NotificationCategory.Message,
        wakeUpScreen: true,
        fullScreenIntent: true,
      ),
    );
    print('✅ Notification created successfully');
  } catch (e) {
    print('❌ Error creating notification: $e');
  }
}
