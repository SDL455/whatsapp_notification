import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../../handlers/firebase_background_handler.dart';
import '../../services/notification_service.dart';
import '../../services/messaging_service.dart';

/// Handles app initialization
/// Sets up Firebase, notifications, and other core services
class AppInitializer {
  AppInitializer._();
  static final AppInitializer instance = AppInitializer._();

  /// Initialize all app services
  Future<void> initialize() async {
    // Initialize Firebase
    await Firebase.initializeApp();
    print('✅ Firebase initialized');

    // Set up Firebase Cloud Messaging background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    print('✅ Firebase Messaging background handler registered');

    // Initialize AwesomeNotifications
    await NotificationService.instance.initialize();
    print('✅ AwesomeNotifications initialized');

    // Initialize FCM token saver after UI starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MessagingService.instance.initAndSyncToken();
    });
  }
}
