import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:get/get.dart';

/// Service for managing AwesomeNotifications
/// Handles initialization and notification event handlers
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _channelKey = 'chat_channel';
  static const String _channelName = 'Chat Notifications';
  static const String _channelDescription = 'ການແຈ້ງເຕືອນຂໍ້ຄວາມໃຫມ່';

  /// Initialize AwesomeNotifications with channels and listeners
  Future<void> initialize() async {
    // Initialize AwesomeNotifications with notification channel
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: _channelKey,
          channelName: _channelName,
          channelDescription: _channelDescription,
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
      onActionReceivedMethod: _onActionReceivedMethod,
      onNotificationCreatedMethod: _onNotificationCreatedMethod,
      onNotificationDisplayedMethod: _onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: _onDismissActionReceivedMethod,
    );

    // Request permission if not already granted
    if (!await AwesomeNotifications().isNotificationAllowed()) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  }

  /// Get the notification channel configuration
  static List<NotificationChannel> get notificationChannels => [
        NotificationChannel(
          channelKey: _channelKey,
          channelName: _channelName,
          channelDescription: _channelDescription,
          importance: NotificationImportance.High,
          defaultPrivacy: NotificationPrivacy.Private,
          playSound: true,
          enableVibration: true,
          defaultRingtoneType: DefaultRingtoneType.Notification,
        )
      ];
}

/// Static method for handling notification actions (required for background notifications)
@pragma("vm:entry-point")
Future<void> _onActionReceivedMethod(ReceivedAction receivedAction) async {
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
Future<void> _onNotificationCreatedMethod(
    ReceivedNotification receivedNotification) async {
  // Called when notification is created
}

/// Static method for handling notification display
@pragma("vm:entry-point")
Future<void> _onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification) async {
  // Called when notification is displayed
}

/// Static method for handling notification dismissal
@pragma("vm:entry-point")
Future<void> _onDismissActionReceivedMethod(
    ReceivedAction receivedAction) async {
  // Called when notification is dismissed
}
