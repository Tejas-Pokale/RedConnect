import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/controllers/theme-controller.dart';

class HealthTipsScreen extends StatefulWidget {
  const HealthTipsScreen({super.key});

  @override
  State<HealthTipsScreen> createState() => _HealthTipsScreenState();
}

class _HealthTipsScreenState extends State<HealthTipsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  final List<Map<String, String>> _tips = [
    {
      "title": "Stay Hydrated 💧",
      "desc": "Drink at least 8 glasses of water daily. Proper hydration helps maintain blood volume, making donations smoother."
    },
    {
      "title": "Eat Iron-Rich Foods 🥬",
      "desc": "Include spinach, lentils, and red meat in your diet to maintain healthy hemoglobin levels."
    },
    {
      "title": "Avoid Alcohol Before Donating 🚫",
      "desc": "Alcohol dehydrates the body and may affect your blood’s quality. Avoid it at least 24 hours before donation."
    },
    {
      "title": "Get Adequate Sleep 😴",
      "desc": "Ensure at least 7-8 hours of sleep before donating to help your body recover faster."
    },
    {
      "title": "Eat a Balanced Meal 🍎",
      "desc": "Avoid donating on an empty stomach. Eat a light, healthy meal before you donate."
    },
    {
      "title": "Rest After Donation 🩸",
      "desc": "Avoid heavy lifting or intense physical activity for at least 24 hours after donation."
    },
  ];

  @override
  void initState() {
    super.initState();
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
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
        centerTitle: true,
        iconTheme: IconThemeData(color: text),
        title: Text("Health Tips", style: TextStyle(color: text, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          _AnimatedBackground(controller: _bgController, primary: primary, background: bg, isDark: isDark),
          ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            itemCount: _tips.length,
            itemBuilder: (context, index) {
              final tip = _tips[index];
              final delay = 100 * index;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 700 + delay),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 20),
                      child: child,
                    ),
                  );
                },
                child: _TipCard(
                  title: tip["title"]!,
                  desc: tip["desc"]!,
                  primary: primary,
                  text: text,
                  sub: sub,
                  isDark: isDark,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String title;
  final String desc;
  final Color primary;
  final Color text;
  final Color sub;
  final bool isDark;

  const _TipCard({
    required this.title,
    required this.desc,
    required this.primary,
    required this.text,
    required this.sub,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: (isDark ? Colors.black : Colors.white).withOpacity(0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primary.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primary.withOpacity(0.15),
            ),
            child: Icon(Icons.favorite_rounded, color: primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: text,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        height: 1.3)),
                const SizedBox(height: 6),
                Text(desc,
                    style: TextStyle(
                      color: sub,
                      fontSize: 13.5,
                      height: 1.5,
                    )),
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
  final Color background;
  final bool isDark;

  const _AnimatedBackground({
    required this.controller,
    required this.primary,
    required this.background,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bleed = isDark ? primary.withOpacity(0.18) : primary.withOpacity(0.12);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final align1 = Alignment.lerp(
          const Alignment(-1, -0.8),
          const Alignment(1, 0.9),
          t,
        )!;
        final align2 = Alignment.lerp(
          const Alignment(1, 0.9),
          const Alignment(-1, -0.7),
          t,
        )!;

        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: align1,
              radius: 1.1,
              colors: [bleed, background],
            ),
          ),
          child: Align(
            alignment: align2,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bleed.withOpacity(isDark ? 0.15 : 0.20),
              ),
            ),
          ),
        );
      },
    );
  }
}
