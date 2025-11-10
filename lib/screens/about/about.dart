import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/controllers/theme-controller.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat(reverse: true);
    _particleController =
        AnimationController(vsync: this, duration: const Duration(seconds: 18))
          ..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final sub = theme.getSubTextColor;
    final bg = theme.getBackgroundColor;
    final isDark = theme.isDarkMode.value;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: text),
        centerTitle: true,
        title: Text(
          "About RedConnect",
          style: TextStyle(color: text, fontWeight: FontWeight.bold),
          
        ),
      ),
      body: Stack(
        children: [
          _AnimatedBackground(
              controller: _bgController, primary: primary, bg: bg, isDark: isDark),
          _FloatingParticles(controller: _particleController, primary: primary),
          NotificationListener<OverscrollIndicatorNotification>(
            onNotification: (overscroll) {
              overscroll.disallowIndicator();
              return true;
            },
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              itemCount: _sections(primary, sub, text, isDark).length,
              itemBuilder: (context, index) {
                final widget = _sections(primary, sub, text, isDark)[index];
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 500 + index * 100),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: widget,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _sections(
      Color primary, Color sub, Color text, bool isDark) {
    return [
      ScaleTransition(
        scale: Tween(begin: 0.85, end: 1.15)
            .animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut)),
        child: Icon(Icons.favorite_rounded, color: primary, size: 100),
      ),
      const SizedBox(height: 15),
      ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: [primary.withOpacity(0.9), primary.withOpacity(0.5)],
        ).createShader(bounds),
        child: const Text(
          "RedConnect",
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        "Connecting Hearts • Saving Lives",
        style: TextStyle(
          color: sub,
          fontStyle: FontStyle.italic,
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 30),

      _glassCard(
        title: "Our Mission ❤️",
        text:
            "RedConnect bridges the gap between donors and those in need. "
            "We make finding blood, plasma, and organ donors fast, safe, and human-centered.",
        icon: Icons.favorite_outline,
        primary: primary,
        isDark: isDark,
      ),
      _glassCard(
        title: "Our Purpose 🌍",
        text:
            "Thousands lose their lives waiting for help. RedConnect ensures that no one faces that alone — "
            "through verified donors, real-time alerts, and location-based matching.",
        icon: Icons.public_rounded,
        primary: primary,
        isDark: isDark,
      ),
      _glassCard(
        title: "Your Safety 🔒",
        text:
            "Privacy and authenticity are at our core. Verified users, secured data, and community-driven reporting "
            "ensure every act of help is genuine and safe.",
        icon: Icons.verified_user_rounded,
        primary: primary,
        isDark: isDark,
      ),
      _glassCard(
        title: "Made with ❤️ in India 🇮🇳",
        text:
            "RedConnect is proudly developed by passionate individuals who believe that technology can bring humanity together.",
        icon: Icons.code_rounded,
        primary: primary,
        isDark: isDark,
      ),

      const SizedBox(height: 25),
      Divider(color: primary.withOpacity(0.3)),
      const SizedBox(height: 10),
      Text("Version 1.0.0", style: TextStyle(color: sub, fontSize: 12)),
      const SizedBox(height: 4),
      Text("© 2025 RedConnect | All Rights Reserved",
          style: TextStyle(color: sub.withOpacity(0.8), fontSize: 12)),
    ];
  }

  Widget _glassCard({
    required String title,
    required String text,
    required IconData icon,
    required Color primary,
    required bool isDark,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withOpacity(0.4)
            : Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primary.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(isDark ? 0.25 : 0.1),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primary.withOpacity(0.18),
            ),
            child: Icon(icon, color: primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withOpacity(0.9)
                        : Colors.black.withOpacity(0.85),
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingParticles extends StatelessWidget {
  final AnimationController controller;
  final Color primary;
  const _FloatingParticles({required this.controller, required this.primary});

  @override
  Widget build(BuildContext context) {
    final random = Random();
    final particles = List.generate(20, (_) {
      final startX = random.nextDouble();
      final startY = random.nextDouble();
      final dx = random.nextDouble() - 0.5;
      final dy = random.nextDouble() - 0.5;
      final size = 2 + random.nextDouble() * 3;
      return {'x': startX, 'y': startY, 'dx': dx, 'dy': dy, 'size': size};
    });

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final width = MediaQuery.of(context).size.width;
        final height = MediaQuery.of(context).size.height;

        return Stack(
          children: particles.map((p) {
            final t = controller.value;
            final x =
                ((p['x'] as double) + (p['dx'] as double) * t * 3) % 1 * width;
            final y =
                ((p['y'] as double) + (p['dy'] as double) * t * 3) % 1 * height;

            return Positioned(
              left: x,
              top: y,
              child: Container(
                width: p['size'] as double,
                height: p['size'] as double,
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.5),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.4),
                      blurRadius: 6,
                      spreadRadius: 1,
                    )
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _AnimatedBackground extends StatelessWidget {
  final AnimationController controller;
  final Color primary;
  final Color bg;
  final bool isDark;

  const _AnimatedBackground({
    required this.controller,
    required this.primary,
    required this.bg,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final glow = isDark ? primary.withOpacity(0.18) : primary.withOpacity(0.1);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final align1 =
            Alignment.lerp(const Alignment(-1, -0.8), const Alignment(1, 0.9), t)!;
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: align1,
              radius: 1.3,
              colors: [glow, bg],
            ),
          ),
        );
      },
    );
  }
}
