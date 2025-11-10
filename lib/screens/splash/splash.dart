import 'dart:async';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/controllers/user-controller.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/helper/helper-functions.dart';
import 'package:redconnect/screens/auth/sign-in/sign-in.dart';
import 'package:redconnect/screens/home/home.dart';
import 'package:redconnect/screens/user-account/create-account/create-account.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Renamed controllers for clarity
  late AnimationController _pulseController;
  late AnimationController _rippleController;

  final userController = Get.put(UserController());

  final List<String> loadingTexts = [
    "Connecting lives...",
    "Spreading hope...",
    "Finding nearby donors...",
    "Synchronizing your heartbeat...",
    "Almost ready ❤️"
  ];

  int currentTextIndex = 0;
  bool navigated = false;

  @override
  void initState() {
    super.initState();

    // Controller for the heart icon's "throb"
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    // Controller for the expanding "sonar" ripples
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(); // No reverse, we want it to loop 0 -> 1

    // Your existing logic for text animation
    Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;
      setState(() {
        currentTextIndex = (currentTextIndex + 1) % loadingTexts.length;
      });
    });

    // Your existing logic for navigation
    Future.delayed(const Duration(seconds: 4), _checkUserAndNavigate);
  }

  // --- YOUR LOGIC (UNCHANGED) ---
  Future<void> _checkUserAndNavigate() async {
    if (navigated) return;
    navigated = true;

    try {
      await userController.fetchUserData();
      final user = userController.currentUser.value;

      if (user == null) {
        Get.offAll(() => const SignInScreen());
      } else {
        final hasProfile = user.profile.name?.isNotEmpty == true &&
            user.profile.bloodGroup?.isNotEmpty == true;
        if (hasProfile) {
          Get.offAll(() => const HomeScreen());
        } else {
          Get.offAll(() => const CreateAccountScreen());
        }
      }
    } catch (_) {
      Get.offAll(() => const SignInScreen());
    }
  }
  // --- END OF YOUR LOGIC ---

  @override
  void dispose() {
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final isDark = theme.isDarkMode.value;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: Container(
        // Static radial gradient for a clean, focused look
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              primary.withOpacity(0.12),
              bgColor,
            ],
            stops: const [0.0, 1.0],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),
              // --- Central Animated Logo ---
              SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // The new "sonar" ripple animation
                    CustomPaint(
                      painter: RipplePainter(
                        animation: _rippleController,
                        color: primary,
                      ),
                      size: const Size(200, 200),
                    ),
                    // The pulsing heart icon
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) {
                        final scale = 1.0 + (0.1 * _pulseController.value);
                        return Transform.scale(
                          scale: scale,
                          child: Icon(
                            Icons.favorite_rounded,
                            color: primary,
                            size: 70,
                            shadows: [
                              BoxShadow(
                                color: primary.withOpacity(0.5),
                                blurRadius: 25,
                              )
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // --- App Title ---
              Text(
                "RedConnect",
                style: TextStyle(
                  color: primary,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(flex: 2),

              // --- Animated Loading Text ---
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  loadingTexts[currentTextIndex],
                  key: ValueKey(loadingTexts[currentTextIndex]),
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- Standard Circular Progress Indicator ---
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(primary.withOpacity(0.7)),
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

/// --- Custom Painter for the Ripple Effect ---
/// This painter draws 3 expanding, fading circles.
class RipplePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  RipplePainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw 3 ripples, staggered by 33%
    for (int i = 0; i < 3; i++) {
      // Calculate this ripple's animation value (0.0 to 1.0)
      final double waveValue = (animation.value - (i * 0.33)).clamp(0.0, 1.0);

      // Only draw if the wave has started
      if (waveValue > 0.0) {
        // As value goes from 0 to 1, opacity goes from 1 to 0
        final double opacity = (1.0 - waveValue).clamp(0.0, 1.0);
        
        paint.color = color.withOpacity(opacity * 0.6); // Make it a bit subtle
        canvas.drawCircle(center, maxRadius * waveValue, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RipplePainter oldDelegate) => false;
}