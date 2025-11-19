import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/routes/app_pages.dart';
import 'app/bindings/initial_binding.dart';
import 'app/services/messaging_service.dart';
import 'app/core/theme/app_theme.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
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

/// Static method for handling notification actions (required for background notifications)
@pragma("vm:entry-point")
Future<void> onActionReceivedMethod(ReceivedAction receivedAction) async {
  // Handle notification action when app is in background/terminated
  // fromUid is the person who sent the message (the one we want to chat with)
  final fromUid = receivedAction.payload?['fromUid'] ?? '';
  if (fromUid.isEmpty) return;

  // Wait for GetX to be initialized
  int attempts = 0;
  while (attempts < 50) {
    // Try for up to 5 seconds (50 * 100ms)
    try {
      if (Get.key.currentState != null) {
        // GetX is ready, navigate now
        await Future.delayed(const Duration(milliseconds: 100));
        if (Get.currentRoute != '/chat') {
          Get.toNamed('/chat', arguments: {'toUid': fromUid});
        }
        return;
      }
    } catch (e) {
      // GetX not ready yet
    }
    await Future.delayed(const Duration(milliseconds: 100));
    attempts++;
  }
}

/// Static method for handling notification creation/display
@pragma("vm:entry-point")
Future<void> onNotificationCreatedMethod(
    ReceivedNotification receivedNotification) async {
  // Called when notification is created
}

/// Static method for handling notification display
@pragma("vm:entry-point")
Future<void> onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification) async {
  // Called when notification is displayed
}

/// Static method for handling notification dismissal
@pragma("vm:entry-point")
Future<void> onDismissActionReceivedMethod(
    ReceivedAction receivedAction) async {
  // Called when notification is dismissed
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize AwesomeNotifications with proper static callbacks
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

  // Set up notification listeners with static methods
  await AwesomeNotifications().setListeners(
    onActionReceivedMethod: onActionReceivedMethod,
    onNotificationCreatedMethod: onNotificationCreatedMethod,
    onNotificationDisplayedMethod: onNotificationDisplayedMethod,
    onDismissActionReceivedMethod: onDismissActionReceivedMethod,
  );

  if (!await AwesomeNotifications().isNotificationAllowed()) {
    await AwesomeNotifications().requestPermissionToSendNotifications();
  }

  // Init FCM token saver after UI starts (optional)
  WidgetsBinding.instance.addPostFrameCallback((_) {
    MessagingService.instance.initAndSyncToken();
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'WhatsApp',
      initialBinding: InitialBinding(),
      getPages: AppPages.routes,
      initialRoute: '/welcome',
      theme: AppTheme.lightTheme,
    );
  }
}
