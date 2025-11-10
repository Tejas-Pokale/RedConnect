import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/controllers/theme-controller.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _particleController;

  // Demo notifications (you can later fetch from Firestore or API)
  final List<Map<String, dynamic>> _notifications = [
    {
      "title": "Blood Camp Near You!",
      "message":
          "A new blood donation camp is happening tomorrow at City Health Center. Join and save lives ❤️",
      "icon": Icons.local_hospital_rounded,
      "time": "2h ago",
      "type": "event"
    },
    {
      "title": "Urgent O+ Blood Required",
      "message":
          "Donor needed for O+ blood type in your area. Respond quickly if you’re eligible.",
      "icon": Icons.bloodtype_rounded,
      "time": "5h ago",
      "type": "alert"
    },
    {
      "title": "Profile Update Reminder",
      "message":
          "Keep your donor details up to date to ensure faster matches and responses.",
      "icon": Icons.person_rounded,
      "time": "1d ago",
      "type": "info"
    },
    {
      "title": "Thank You for Donating!",
      "message":
          "You’ve made a real difference today. Your donation has been recorded successfully.",
      "icon": Icons.favorite_rounded,
      "time": "2d ago",
      "type": "thank"
    },
  ];

  @override
  void initState() {
    super.initState();
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat(reverse: true);
    _particleController =
        AnimationController(vsync: this, duration: const Duration(seconds: 20))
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
          "Notifications",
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              physics: const BouncingScrollPhysics(),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final n = _notifications[index];
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 500 + (index * 100)),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 30 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: _NotificationCard(
                    icon: n['icon'],
                    title: n['title'],
                    message: n['message'],
                    time: n['time'],
                    type: n['type'],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String time;
  final String type;

  const _NotificationCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
  });

  Color _typeColor(ThemeController theme) {
    switch (type) {
      case "alert":
        return Colors.redAccent;
      case "event":
        return theme.getPrimaryColor;
      case "info":
        return Colors.blueAccent;
      case "thank":
        return Colors.greenAccent.shade400;
      default:
        return theme.getPrimaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final sub = theme.getSubTextColor;
    final isDark = theme.isDarkMode.value;
    final accent = _typeColor(theme);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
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
              color: accent.withOpacity(0.2),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: text,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                const SizedBox(height: 6),
                Text(message,
                    style: TextStyle(
                        color: sub.withOpacity(0.85),
                        fontSize: 13.5,
                        height: 1.4)),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    time,
                    style: TextStyle(
                        color: sub.withOpacity(0.7),
                        fontSize: 12,
                        fontStyle: FontStyle.italic),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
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
