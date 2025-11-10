import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:redconnect/controllers/theme-controller.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _particleController;

  final TextEditingController _messageCtrl = TextEditingController();
  final TextEditingController _subjectCtrl = TextEditingController();

  String _category = "App Experience";
  double _rating = 4;
  bool _submitting = false;

  final List<String> _categories = [
    "App Experience",
    "Bug Report",
    "Feature Request",
    "UI / Design",
    "Other"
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
    _messageCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final error = theme.getErrorColor;

    if (_subjectCtrl.text.trim().isEmpty || _messageCtrl.text.trim().isEmpty) {
      Get.snackbar(
        "Missing Fields",
        "Please enter both subject and feedback message.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: error.withOpacity(0.9),
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('feedback').add({
        "userId": user?.uid,
        "email": user?.email,
        "category": _category,
        "subject": _subjectCtrl.text.trim(),
        "message": _messageCtrl.text.trim(),
        "rating": _rating,
        "timestamp": FieldValue.serverTimestamp(),
      });

      _subjectCtrl.clear();
      _messageCtrl.clear();
      _rating = 4;
      _category = "App Experience";

      Get.snackbar(
        "Thank You!",
        "Your feedback has been submitted successfully ❤️",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: primary.withOpacity(0.9),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        "Could not submit feedback. Try again.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: error.withOpacity(0.9),
        colorText: Colors.white,
      );
    } finally {
      setState(() => _submitting = false);
    }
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
        title: Text("Feedback",
            style: TextStyle(color: text, fontWeight: FontWeight.bold)),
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
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                          offset: Offset(0, 30 * (1 - value)), child: child),
                    );
                  },
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Icon(Icons.feedback_rounded,
                          color: primary.withOpacity(0.9), size: 90),
                      const SizedBox(height: 10),
                      Text(
                        "We value your thoughts!",
                        style: TextStyle(
                          color: text,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Share your feedback to help us improve RedConnect ❤️",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: sub, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Category Dropdown
                _GlassField(
                  label: "Feedback Type",
                  child: DropdownButtonFormField<String>(
                    value: _category,
                    dropdownColor:
                        (isDark ? Colors.black : Colors.white).withOpacity(0.85),
                    items: _categories
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e, style: TextStyle(color: text)),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _category = v ?? "App Experience"),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                _GlassField(
                  label: "Subject",
                  child: TextField(
                    controller: _subjectCtrl,
                    style: TextStyle(color: text),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "Short summary (e.g. Bug on home page)",
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                _GlassField(
                  label: "Message",
                  child: TextField(
                    controller: _messageCtrl,
                    minLines: 4,
                    maxLines: 6,
                    style: TextStyle(color: text),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "Describe your feedback here...",
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Overall Rating",
                      style: TextStyle(
                          color: text,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final filled = i < _rating;
                    return GestureDetector(
                      onTap: () => setState(() => _rating = i + 1),
                      child: AnimatedScale(
                        scale: filled ? 1.2 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          filled
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: filled ? primary : sub.withOpacity(0.6),
                          size: 32,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 30),

                ElevatedButton.icon(
                  onPressed: _submitting ? null : _submitFeedback,
                  icon: const Icon(Icons.send_rounded),
                  label: _submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Submit Feedback"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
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

class _GlassField extends StatelessWidget {
  final String label;
  final Widget child;

  const _GlassField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final isDark = theme.isDarkMode.value;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withOpacity(0.4)
            : Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(isDark ? 0.25 : 0.1),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: text.withOpacity(0.8),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

// Background + floating particles reused from Settings aesthetics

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
