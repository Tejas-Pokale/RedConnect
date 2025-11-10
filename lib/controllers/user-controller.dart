import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/models/user-model.dart';
import 'package:redconnect/screens/auth/sign-in/sign-in.dart';

class UserController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Rxn<UserModel> currentUser = Rxn<UserModel>();
  RxBool isLoading = false.obs;

  late StreamSubscription<User?> _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userDocSub;

  var logger = Logger();

  @override
  void onInit() {
    super.onInit();

    // Listen to Firebase Auth state
    _authSub = _auth.authStateChanges().listen((user) async {
      if (user != null) {
        await _listenToUserDoc(user.uid);
      } else {
        await _cancelUserDocSubscription();
        currentUser.value = null;
      }
    });
  }

  /// Stream listener for real-time updates from Firestore
  Future<void> _listenToUserDoc(String uid) async {
    await _cancelUserDocSubscription();

    _userDocSub = _firestore.collection('users').doc(uid).snapshots().listen(
      (doc) {
        if (doc.exists && doc.data() != null) {
          final userData = UserModel.fromDocumentSnapshot(doc);
          currentUser.value = userData;
          logger.i("🔁 User data updated in real-time: ${userData.profile.name}");
        } else {
          logger.w("⚠️ User document missing or empty for UID: $uid");
          currentUser.value = null;
        }
      },
      onError: (error) {
        logger.e("❌ Firestore user stream error: $error");
        _showErrorSnackbar("Realtime update failed", error.toString());
      },
    );
  }

  Future<void> _cancelUserDocSubscription() async {
    await _userDocSub?.cancel();
    _userDocSub = null;
  }

  @override
  void onClose() {
    _authSub.cancel();
    _cancelUserDocSubscription();
    super.onClose();
  }

  /// Fetch user document manually (fallback)
  Future<void> fetchUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      isLoading.value = true;
      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) {
        throw Exception("User document not found. Please create your profile.");
      }

      logger.i('User data exist :) ${doc.data()}');

      final userData = UserModel.fromDocumentSnapshot(doc);
      currentUser.value = userData;

      
      debugPrint("✅ User data loaded: ${userData.profile.name}");
    } catch (e) {
      _showErrorSnackbar("Error fetching profile", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateUserData(UserModel user) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      _showErrorSnackbar("Error", "No logged-in user found.");
      return;
    }

    try {
      isLoading.value = true;

      await _firestore
          .collection('users')
          .doc(uid)
          .set(user.toMap(), SetOptions(merge: true));

      _showSuccessSnackbar("Profile updated successfully!");


    } catch (e) {
      _showErrorSnackbar("Update failed", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateField(String fieldPath, dynamic value) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      await _firestore.collection('users').doc(uid).update({fieldPath: value});
    } catch (e) {
      _showErrorSnackbar("Error updating field", e.toString());
    }
  }

  Future<void> refreshUser() async => await fetchUserData();

  bool get isProfileComplete {
    final user = currentUser.value;
    if (user == null) return false;
    final profile = user.profile;
    return (profile.name?.isNotEmpty ?? false) &&
        (profile.phone?.isNotEmpty ?? false) &&
        (profile.bloodGroup?.isNotEmpty ?? false);
  }

  Future<void> signOut() async {
    final theme = Get.find<ThemeController>();
    try {
      EasyLoading.show(status: 'Signing out...');
      await _auth.signOut();
      await _cancelUserDocSubscription();
      currentUser.value = null;
      EasyLoading.dismiss();

      Get.offAll(() => const SignInScreen());
      Get.snackbar(
        "Success",
        "You have been signed out successfully.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.getPrimaryColor.withOpacity(0.9),
        colorText: Colors.white,
      );
    } catch (e) {
      EasyLoading.dismiss();
      _showErrorSnackbar("Sign out failed", e.toString());
    }
  }

  Map<String, dynamic> get userAsMap =>
      currentUser.value?.toMap() ?? <String, dynamic>{};

  Future<void> updateProfileName(String newName) async {
    final user = currentUser.value;
    if (user == null) return;

    final updated = user.copyWith(
      profile: user.profile.copyWith(name: newName),
    );
    await updateUserData(updated);
  }

  Future<void> updateBloodGroup(String newGroup) async {
    final user = currentUser.value;
    if (user == null) return;

    final updated = user.copyWith(
      profile: user.profile.copyWith(bloodGroup: newGroup),
    );
    await updateUserData(updated);
  }

  Future<void> updateLocation(
      double latitude, double longitude, String city) async {
    final user = currentUser.value;
    if (user == null) return;

    final updated = user.copyWith(
      profile: user.profile.copyWith(
        latitude: latitude,
        longitude: longitude,
        city: city,
      ),
    );
    await updateUserData(updated);
  }

  void _showErrorSnackbar(String title, String message) {
    final theme = Get.isRegistered<ThemeController>()
        ? Get.find<ThemeController>()
        : ThemeController();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.getErrorColor.withOpacity(0.9),
        colorText: Colors.white,
      );
    });
  }

  void _showSuccessSnackbar(String message) {
    final theme = Get.isRegistered<ThemeController>()
        ? Get.find<ThemeController>()
        : ThemeController();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      Get.snackbar(
        "Success",
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.getPrimaryColor.withOpacity(0.9),
        colorText: Colors.white,
      );
    });
  }
}
