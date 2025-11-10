// lib/services/notification_service.dart
import 'dart:convert';
import 'dart:typed_data'; // Required for Int64List

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

// --- GLOBAL NAVIGATION KEY (NEEDED IF YOU NAVIGATE FROM STATIC METHODS) ---
// Kept for consistency, though GetX often manages its own navigation context.
GlobalKey<NavigatorState>? globalNavigatorKey;

var logger = Logger();

// --- IMPORTANT: TOP-LEVEL FUNCTIONS FOR BACKGROUND FCM MESSAGES ---
@pragma("vm:entry-point")
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized for background processing.
  // This is crucial for handling messages when the app is terminated or in the background.
  await Firebase.initializeApp();
  debugPrint("Handling a background FCM message: ${message.messageId}");

  // Crucial: Display the Awesome Notification using the data payload.
  // The 'NotificationService.instance' ensures you're calling the method on the singleton.
  NotificationService.instance.showNotificationFromFCM(message);
}

// --- AWESOME NOTIFICATIONS ACTION/LIFECYCLE HANDLERS ---
@pragma("vm:entry-point")
Future<void> onNotificationCreatedMethod(ReceivedNotification receivedNotification) async {
  debugPrint('Notification created: ${receivedNotification.body}');
  // You can add logic here for when a notification is created (e.g., in-app alert, logging).
}

@pragma("vm:entry-point")
Future<void> onNotificationDisplayedMethod(ReceivedNotification receivedNotification) async {
  debugPrint('Notification displayed: ${receivedNotification.body}');
  // This is a good place to update your app's UI if it's visible, e.g., show a snackbar.
}

@pragma("vm:entry-point")
Future<void> onNotificationDismissedMethod(ReceivedAction receivedAction) async {
  debugPrint('Notification dismissed: ${receivedAction.id}');
  // Log the dismissal or perform cleanup if needed.
}

@pragma("vm:entry-point")
Future<void> onActionReceivedMethod(ReceivedAction receivedAction) async {
  debugPrint('Action received: ${receivedAction.actionType}');
  if (receivedAction.payload != null) {
    logger.i('Payload: ${receivedAction.payload}');

    // ActionType.Default is for when the notification body itself is tapped,
    // or a button without a specific actionType is tapped.
    // ActionType.SilentBackgroundAction is used for background-only actions.
    if (receivedAction.actionType == ActionType.Default ||
        receivedAction.actionType == ActionType.SilentBackgroundAction) {
      if (receivedAction.payload!['type'] == 'emergency_alert' &&
          receivedAction.payload!['emergencyId'] != null) {
        logger.i('Navigating to emergency screen from notification action.');
        // Use Get.toNamed for navigation, ensuring it runs on the main isolate.
        Get.toNamed(
          '/emergency_details',
          arguments: {
            'emergencyId': receivedAction.payload!['emergencyId']!,
            'pincode': receivedAction.payload!['pincode']!,
            'location': receivedAction.payload!['location']!,
            'name': receivedAction.payload!['name'],
            'age': receivedAction.payload!['age'],
            'gender': receivedAction.payload!['gender'],
            'phoneNumber': receivedAction.payload!['phoneNumber'],
            'profilePicUrl': receivedAction.payload!['profilePicUrl'],
            'latitude': receivedAction.payload!['latitude'],
            'longitude': receivedAction.payload!['longitude'],
          },
        );
      }
    } else if (receivedAction.actionType == ActionType.DismissAction) { // Using ActionType.Dismiss for explicit dismiss buttons
      debugPrint("Notification dismissed via action: ${receivedAction.id}");
      // Awesome Notifications handles the actual dismissal for ActionType.Dismiss.
      // Add any custom logic here, like updating a status in Firestore.
    } else if (receivedAction.actionType == ActionType.KeepOnTop) {
      debugPrint("Notification kept on foreground via action: ${receivedAction.id}");
      // Logic for keeping notification visible after interaction, if needed.
    }
    // You can add more 'else if' blocks for other custom action keys here.
  }
}

class NotificationService {
  static const String EMERGENCY_CHANNEL_KEY = 'emergency_channel';
  static const String DEFAULT_CHANNEL_KEY = 'default_channel';

  // Singleton instance
  NotificationService._(); // Private constructor
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  Future<void> initializeNotifications() async {
    // 1. Initialize Awesome Notifications with channels
    await AwesomeNotifications().initialize(
      null, // Use default app icon (e.g., '@mipmap/ic_launcher' for Android)
      [
        // --- EMERGENCY CHANNEL CONFIGURATION ---
        // This channel is designed for critical alerts that demand immediate attention.
        NotificationChannel(
          channelKey: EMERGENCY_CHANNEL_KEY,
          channelName: 'Emergency Alerts',

          channelDescription:
              'Notifications for critical emergency situations requiring immediate attention.',
          defaultColor: const Color(0xFF9D50DD), // A prominent color for the notification icon/dot
          ledColor: Colors.red, // LED light color for devices that support it
          importance: NotificationImportance.Max, // Highest importance: shows as heads-up, plays sound, vibrates.
          channelShowBadge: true, // Show badge count on app icon
          playSound: true, // Play the defined sound
          enableLights: true, // Enable LED lights
          enableVibration: true, // Enable vibration
          // Custom sound source: 'resource://raw/emergency_alarm' refers to 'res/raw/emergency_alarm.mp3' in Android.
          //soundSource: 'resource://raw/emergency_alarm',
          // Custom vibration pattern: [delay, vibrate, pause, vibrate, ...]
          vibrationPattern: Int64List.fromList([0, 1000, 500, 1000, 500, 1000]),
          locked: true, // Makes the notification persistent in the notification tray (cannot be swiped away easily)
          criticalAlerts: true, // For Android 12+ to bypass Do Not Disturb (DND) mode
          channelGroupKey: 'basic_channel_group', // Group channels if you have multiple related ones
          onlyAlertOnce: false, // Ensures repeat alerts show new heads-up notifications (crucial for emergencies)
        ),
        // Default Channel for less critical notifications
        NotificationChannel(
          channelKey: DEFAULT_CHANNEL_KEY,
          channelName: 'Basic Notifications',
          channelDescription: 'Default channel for general notifications.',
          defaultColor: const Color(0xFF92A8D1),
          ledColor: Colors.white,
          importance: NotificationImportance.Default,
          playSound: true,
          enableVibration: true,
        ),
      ],
      debug: true, // Set to 'false' in production for less console output
    );

    // 2. Request Notification Permissions if not already granted
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }

    // 3. Set up Awesome Notifications action and lifecycle listeners
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
      onNotificationCreatedMethod: onNotificationCreatedMethod,
      onNotificationDisplayedMethod: onNotificationDisplayedMethod,
      //onNotificationDismissedMethod: onNotificationDismissedMethod, // Ensured this is enabled
    );

    // 4. Set up Firebase Messaging listeners (foreground, background, terminated states)
    _setupFirebaseMessagingListeners();

    // 5. Request FCM Token and listen for token refreshes
    //_requestFcmTokenAndRegisterListeners();
  }

  void _setupFirebaseMessagingListeners() {
    // Handles FCM messages when the app is in the background or terminated.
    // This calls the top-level function `_firebaseMessagingBackgroundHandler`.
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handles FCM messages when the app is in the foreground.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM message received in foreground!');
      debugPrint('Message data: ${message.data}');
      // Display the Awesome Notification using the data payload.
      showNotificationFromFCM(message);
    });

    // Handles scenarios where the app is in the background and is opened by tapping
    // an Awesome Notification (which was triggered by a data-only FCM).
    // Navigation is now centralized via `onActionReceivedMethod`.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM message opened app from background (via tapping Awesome Notif)!');
      debugPrint('Message data: ${message.data}');
      // No direct navigation here. `onActionReceivedMethod` handles user interaction.
    });

    // Handles scenarios where the app is terminated and launched by tapping an
    // Awesome Notification (triggered by a data-only FCM).
    // Navigation should be handled by `AwesomeNotifications().getInitialNotificationAction()` in main.dart.
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        debugPrint('App launched from terminated state by FCM!');
        debugPrint('Message data: ${message.data}');
        // No direct navigation here. The initial action is processed in main.dart.
      }
    });
  }

  Future<void> _requestFcmTokenAndRegisterListeners() async {
    String? fcmToken = await FirebaseMessaging.instance.getToken();
    logger.i("FCM Token: $fcmToken");

    String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null && fcmToken != null) {
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'fcmToken': fcmToken,
      }, SetOptions(merge: true));
      logger.i("FCM token updated in Firestore for user $userId");
    }

    // Listen for token refreshes and update Firestore.
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      logger.i("New FCM Token: $newToken");
      String? userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null && newToken != null) {
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'fcmToken': newToken,
        }, SetOptions(merge: true));
        logger.i("FCM token updated in Firestore for user $userId");
      }
    });
  }

  /// Method to display a notification using Awesome Notifications from a data-only FCM RemoteMessage.
  Future<void> showNotificationFromFCM(RemoteMessage message) async {
    // For data-only payloads, `message.notification` will be null.
    // We strictly rely on `message.data` for all notification content.
    Map<String, dynamic> data = message.data;

    String title = data['title'] ?? 'New Notification';
    String body = data['body'] ?? 'You have a new message.';

    // Ensure all custom FCM data is passed to the payload for access in action handlers.
    Map<String, String> payload = data.map((key, value) => MapEntry(key, value.toString()));

    // Generate a unique ID for the notification. Use 'id' from data if available.
    int id = int.tryParse(data['id']?.toString() ?? '') ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;

    bool isEmergency = payload['type'] == 'emergency_alert';

    List<NotificationActionButton> actionButtons = [];
    if (data['actionButtons'] is String) {
      try {
        List<dynamic> jsonButtons = json.decode(data['actionButtons']);
        actionButtons = jsonButtons.map((btn) {
          ActionType actionType = ActionType.values.firstWhere(
            (e) => e.toString().split('.').last == btn['actionType'],
            orElse: () => ActionType.Default,
          );

          Color? buttonColor;
          bool isDangerous = false;
          

          // Apply professional styling based on button key
          if (btn['key'] == 'VIEW_DETAILS') {
            buttonColor = Colors.green.shade700;
           
          } else if (btn['key'] == 'DISMISS') {
            buttonColor = Colors.red.shade700;
            isDangerous = true; // Visually indicate a destructive action (Android)
            
          } else if (btn['key'] == 'CALL_HELPLINE') {
            buttonColor = Colors.blue.shade700;
           
          }

          return NotificationActionButton(
            key: btn['key'],
            label: btn['label'],
            actionType: actionType,
            color: buttonColor, // Set button text color
            isDangerousOption: isDangerous, // Mark as dangerous (Android visual hint)
          
            // Add 'icon' property if you have drawable icons to display alongside the label.
            // For example: icon: 'resource://drawable/ic_phone_call',
          );
        }).toList();
      } catch (e) {
        debugPrint('Failed to parse action buttons from FCM data: $e');
      }
    }

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: isEmergency ? EMERGENCY_CHANNEL_KEY : DEFAULT_CHANNEL_KEY,
        title: title,
        body: body,
        payload: payload, // All custom data from FCM message
        wakeUpScreen: false, // Prevents screen from turning on automatically (can be true for critical alarms)
        fullScreenIntent: false, // Prevents full-screen takeover on Android (can be true for critical alarms)
        category: isEmergency
            ? NotificationCategory.Alarm // Use .Alarm for persistent, high-priority alerts with sound/vibration
            : NotificationCategory.Message,
        autoDismissible: !isEmergency, // Emergency alerts should remain until manually dismissed
        showWhen: true, // Display the time the notification was sent
        criticalAlert: isEmergency, // Ensures high priority alerts bypass DND on Android 12+
        // `customSound` is configured in the channel, so no need to set it here again.
       notificationLayout:  NotificationLayout.BigText,
      ),

      actionButtons: actionButtons,
    );
  }

  /// Example of a test notification triggered directly from the app (not via FCM).
  /// This helps in testing the notification display and action handling locally.
  Future<void> showTestNotification() async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: EMERGENCY_CHANNEL_KEY,
        title: 'Test Emergency Alert (App Triggered)',
        body: 'This is a test notification triggered from within the app for demonstration purposes.',
        payload: {
          'type': 'emergency_alert',
          'emergencyId': 'test_app_id_456',
          'pincode': '440022',
          'location': 'Near Lokmat Bhavan, Nagpur',
          'name': 'Test User',
          'age': '20',
          'gender': 'Female',
          'phoneNumber': '+911234567890',
          'profilePicUrl': '[https://avatars.githubusercontent.com/u/74523351?v=4](https://avatars.githubusercontent.com/u/74523351?v=4)',
          'latitude': '21.1458',
          'longitude': '79.0882',
        },
        wakeUpScreen: false,
        fullScreenIntent: false,
        category: NotificationCategory.Alarm,
        autoDismissible: false,
        criticalAlert: true,
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'VIEW_DETAILS',
          label: 'View Details',
          actionType: ActionType.Default,
          color: Colors.green.shade700,
          
        ),
        NotificationActionButton(
          key: 'CALL_HELPLINE',
          label: 'Call Helpline',
          actionType: ActionType.Default, // You might consider ActionType.SilentAction if this just triggers a call and doesn't need to open the app right away.
          color: Colors.blue.shade700,
         
        ),
        NotificationActionButton(
          key: 'DISMISS',
          label: 'Dismiss Alert',
          actionType: ActionType.DismissAction, // This specific action type automatically dismisses the notification.
          color: Colors.red.shade700,
          isDangerousOption: true, // Adds a red tint on Android for dangerous actions.
        
        ),
      ],
    );
  }
}