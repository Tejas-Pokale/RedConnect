// lib/controllers/fcm_controller.dart
import 'dart:async';

import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:logger/logger.dart';
import 'package:redconnect/controllers/user-controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

var logger = Logger();

class FCMController extends GetxController {
  final RxString _fcmToken = ''.obs; // Reactive variable for the token
  static const String _fcmTokenKey = 'fcmToken'; // SharedPreferences key

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final userController = Get.find<UserController>();

  @override
  void onInit() {
    super.onInit();
    _initializeFCMTokenManagement();
  }

  String get fcmToken => _fcmToken.value; // Expose token getter

  // This method encapsulates the token management logic
  Future<void> _initializeFCMTokenManagement() async {
    // 1. Request notification permissions (essential for iOS/Web, good practice for Android)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('FCMController: User granted permission for notifications.');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('FCMController: User granted provisional permission.');
    } else {
      print('FCMController: User declined or has not accepted permission.');
      // You might want to inform the user about the need for permissions for full functionality
    }

    // 2. Retrieve and persist the initial FCM token
    await _retrieveAndPersistToken();

    // 3. Listen for token refreshes
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('FCMController: FCM Token Refreshed: $newToken');
      _retrieveAndPersistToken(newToken: newToken); // Persist the new token
    });
  }

  // Core logic: Retrieve token, compare with stored, update locally and in Firestore
  Future<void> _retrieveAndPersistToken({String? newToken}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedToken = prefs.getString(_fcmTokenKey);
    String? currentFcmToken = newToken ?? await _firebaseMessaging.getToken();

    if (currentFcmToken != null) {
      // Check if the token has changed or if it's the first time storing
      if(userController.currentUser.value != null && userController.currentUser.value!.fcmToken == null){
        await _updateFcmTokenInFirestore(userController.currentUser.value!.uid, currentFcmToken);
      }
      if (currentFcmToken != storedToken || storedToken == null) {
        _fcmToken.value = currentFcmToken; // Update reactive variable
        await prefs.setString(
          _fcmTokenKey,
          currentFcmToken,
        ); // Store in SharedPreferences
        print('FCMController: New FCM Token stored locally: $currentFcmToken');

        // Persist to Firestore ONLY if a user is logged in
        if (_auth.currentUser != null) {
          await _updateFcmTokenInFirestore(
            _auth.currentUser!.uid,
            currentFcmToken,
          );
        } else {
          // If user is not logged in yet, set up a one-time listener
          // This ensures token is saved as soon as user logs in.
          // Store the subscription so it can be cancelled.
          late StreamSubscription<User?> authSubscription;
          authSubscription = _auth.authStateChanges().listen((
            User? user,
          ) async {
            if (user != null) {
              await _updateFcmTokenInFirestore(user.uid, currentFcmToken);
              authSubscription
                  .cancel(); // Cancel listener after successful update
            }
          });
          print('FCMController: Waiting for user to log in to save FCM token.');
        }
      } else {
        print('FCMController: FCM Token unchanged: $currentFcmToken');
        // Ensure reactive variable is updated on app restart even if token is unchanged
        if (_fcmToken.value.isEmpty && storedToken != null) {
          _fcmToken.value = storedToken;
        }
      }
    } else {
      print('FCMController: Failed to get FCM Token. It is null.');
    }
  }

  // Updates the FCM token in the 'users' collection in Firestore
  Future<void> _updateFcmTokenInFirestore(String uid, String token) async {
    try {
      await _firestore.collection('users').doc(uid).set(
        {'fcmToken': token},
        SetOptions(merge: true), // Only updates the 'fcmToken' field
      );
      logger.i('FCMController: FCM Token updated in Firestore for user $uid.');
    } catch (e) {
      print('FCMController: Error updating FCM token in Firestore: $e');
    }
  }

  // Method to manually trigger a token refresh and save (e.g., from settings screen)
  Future<void> forceRefreshAndSaveToken() async {
    print('FCMController: Force refreshing FCM token...');
    await _firebaseMessaging.deleteToken(); // Invalidate current token
    await _retrieveAndPersistToken(); // This will generate a new token
  }

  Future<void> subscribeToDonationTopic(String bloodGroup) async {
  final sanitizedGroup = bloodGroup.replaceAll(' ', '').replaceAll("+", "plus").replaceAll("-", "minus") ;
  final topic = 'donate-$sanitizedGroup';
  await FirebaseMessaging.instance.subscribeToTopic(topic);
  logger.i('✅ Subscribed to topic: $topic');
}

}
