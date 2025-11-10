import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:redconnect/controllers/location-controller.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/screens/auth/sign-in/sign-in.dart';
import 'package:redconnect/screens/home/home.dart';
import 'package:redconnect/screens/splash/splash.dart';
import 'package:redconnect/services/notifications-service.dart';
import 'package:redconnect/services/stream-service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Connect Stream
  await StreamService.connectUser();

  await NotificationService.instance.initializeNotifications();

  // Initialize ThemeController
  Get.lazyPut(() => ThemeController());
  Get.lazyPut(() => LocationController());

  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;

  runApp(RedConnectApp(isDarkMode: isDarkMode));
}

class RedConnectApp extends StatelessWidget {
  final bool isDarkMode;
  const RedConnectApp({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find<ThemeController>();

    return ThemeProvider(
      initTheme: isDarkMode
          ? ThemeController.darkTheme
          : ThemeController.lightTheme,
      builder: (context, myTheme) {
        return Obx(
          () => GetMaterialApp(
            title: 'RedConnect',
            debugShowCheckedModeBanner: false,
            theme: myTheme,
            darkTheme: ThemeController.darkTheme,
            themeMode: themeController.isDarkMode.value
                ? ThemeMode.dark
                : ThemeMode.light,
             builder: EasyLoading.init(builder: (context, child) {
              // Wrap EasyLoading around StreamChat
              return StreamChat(
                client: StreamService.client,
                child: child!,
              );
            }),
            home: StreamChat(
              client: StreamService.client,
              child: const SplashScreen(),
            ),
          ),
        );
      },
    );
  }
}
