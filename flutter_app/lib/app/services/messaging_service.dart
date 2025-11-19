import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:awesome_notifications/awesome_notifications.dart';

class MessagingService {
  MessagingService._();
  static final MessagingService instance = MessagingService._();

  final _fcm = FirebaseMessaging.instance;

  Future<void> initAndSyncToken() async {
    print('🔥 Initializing FCM...');
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((message) async {
      print('📨 Foreground message received: ${message.messageId}');

      // Get data from message
      final data = message.data;
      print('📦 Foreground message data: $data');

      final title =
          data['title'] ?? message.notification?.title ?? 'ຂໍ້ຄວາມໃຫມ່';
      final body =
          data['body'] ?? message.notification?.body ?? 'ທ່ານໄດ້ຮັບຂໍ້ຄວາມໃຫມ່';

      print('📱 Creating foreground notification: $title - $body');

      try {
        await AwesomeNotifications().createNotification(
          content: NotificationContent(
            id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
            channelKey: 'chat_channel',
            title: title,
            body: body,
            notificationLayout: NotificationLayout.Messaging,
            payload: {
              'fromUid': data['fromUid'] ?? '',
              'toUid': data['toUid'] ?? '',
              'chatId': data['chatId'] ?? '',
              'messageId': data['messageId'] ?? '',
              'senderName': data['senderName'] ?? '',
              'type': data['type'] ?? '',
            },
            category: NotificationCategory.Message,
            wakeUpScreen: true,
          ),
        );
        print('✅ Foreground notification created');
      } catch (e) {
        print('❌ Error creating foreground notification: $e');
      }
    });

    final token = await _fcm.getToken();
    print('🔑 FCM Token: $token');

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null && token != null) {
      print('💾 Saving FCM token for user: $uid');
      final ref = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('fcmTokens')
          .doc(token);
      await ref.set(
          {'createdAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      print('✅ FCM token saved successfully');
    } else {
      print('⚠️ Cannot save token - uid: $uid, token: $token');
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      print('🔄 FCM token refreshed: $newToken');
      final uid2 = FirebaseAuth.instance.currentUser?.uid;
      if (uid2 != null) {
        print('💾 Saving refreshed FCM token for user: $uid2');
        final ref = FirebaseFirestore.instance
            .collection('users')
            .doc(uid2)
            .collection('fcmTokens')
            .doc(newToken);
        await ref.set({'createdAt': FieldValue.serverTimestamp()},
            SetOptions(merge: true));
        print('✅ Refreshed FCM token saved successfully');
      }
    });

    // Note: AwesomeNotifications listeners are now set up in main.dart
    // using static methods for proper background notification handling
  }
}
