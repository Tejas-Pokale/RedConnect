import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/helper/helper-functions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/controllers/user-controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _particleController;

  bool _notificationsEnabled = true;
  bool _locationEnabled = true;
  bool _dataSaver = false;

  final userController = Get.find<UserController>();

  @override
  void initState() {
    super.initState();

    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..repeat(reverse: true);

    _particleController = AnimationController(
        vsync: this, duration: const Duration(seconds: 20))
      ..repeat();

    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      _locationEnabled = prefs.getBool('location') ?? true;
      _dataSaver = prefs.getBool('data_saver') ?? false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', _notificationsEnabled);
    await prefs.setBool('location', _locationEnabled);
    await prefs.setBool('data_saver', _dataSaver);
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

    return Obx(() {
      final primary = theme.getPrimaryColor;
      final text = theme.getTextColor;
      final sub = theme.getSubTextColor;
      final bg = theme.getBackgroundColor;
      final isDark = theme.isDarkMode.value;

      return Scaffold(
        extendBodyBehindAppBar: false,
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: text),
          centerTitle: true,
          title: Text("Settings",
              style: TextStyle(color: text, fontWeight: FontWeight.bold)),
        ),
        body: Stack(
          children: [
            _AnimatedBackground(
              controller: _bgController,
              primary: primary,
              bg: bg,
              isDark: isDark,
            ),
            _FloatingParticles(
              controller: _particleController,
              primary: primary,
            ),
            NotificationListener<OverscrollIndicatorNotification>(
              onNotification: (overscroll) {
                overscroll.disallowIndicator();
                return true;
              },
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 90, 20, 50),
                itemCount: _tiles(context, theme).length,
                itemBuilder: (context, index) {
                  final item = _tiles(context, theme)[index];
                  // Animated entry on scroll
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
                    child: item,
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  List<Widget> _tiles(BuildContext context, ThemeController theme) {
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final sub = theme.getSubTextColor;

    return [
      Center(
        child: Icon(Icons.settings_rounded,
            color: primary.withOpacity(0.9), size: 90),
      ),
      const SizedBox(height: 10),
      Center(
        child: Text(
          "Customize your RedConnect experience",
          style: TextStyle(
            color: sub,
            fontSize: 14,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: 30),

      _SectionHeader("Appearance", text),
      _GlassTile(
        icon: Icons.brightness_6_rounded,
        title: "Dark Mode",
        subtitle: "Toggle between light and dark themes",
        trailing: Obx(() => Switch(
              value: theme.isDarkMode.value,
              activeColor: primary,
              onChanged: (_) => theme.toggleTheme(context),
            )),
      ),
      const SizedBox(height: 10),

      _SectionHeader("Notifications", text),
      _GlassTile(
        icon: Icons.notifications_active_rounded,
        title: "Enable Notifications",
        subtitle: "Stay updated about donation alerts",
        trailing: Switch(
          value: _notificationsEnabled,
          activeColor: primary,
          onChanged: (v) {
            setState(() => _notificationsEnabled = v);
            _saveSettings();
          },
        ),
      ),
      const SizedBox(height: 10),

      _SectionHeader("Privacy & Location", text),
      _GlassTile(
        icon: Icons.location_on_rounded,
        title: "Allow Location Access",
        subtitle: "Used to find nearby donors and camps",
        trailing: Switch(
          value: _locationEnabled,
          activeColor: primary,
          onChanged: (v) {
            setState(() => _locationEnabled = v);
            _saveSettings();
          },
        ),
      ),
      _GlassTile(
        icon: Icons.lock_outline_rounded,
        title: "Privacy Settings",
        subtitle: "Manage who can see your activity",
        onTap: () => Get.snackbar(
          "Coming Soon",
          "Privacy controls will be available soon.",
          backgroundColor: primary.withOpacity(0.1),
          colorText: text,
        ),
      ),
      const SizedBox(height: 10),

      _SectionHeader("Data & Storage", text),
      _GlassTile(
        icon: Icons.data_saver_on_rounded,
        title: "Data Saver Mode",
        subtitle: "Reduce background usage and animation",
        trailing: Switch(
          value: _dataSaver,
          activeColor: primary,
          onChanged: (v) {
            setState(() => _dataSaver = v);
            _saveSettings();
          },
        ),
      ),
      _GlassTile(
        icon: Icons.delete_outline_rounded,
        title: "Clear Cached Data",
        subtitle: "Free up temporary space",
        onTap: () => Get.snackbar(
          "Cache Cleared",
          "Temporary app data has been removed.",
          backgroundColor: primary.withOpacity(0.1),
          colorText: text,
        ),
      ),
      const SizedBox(height: 10),

      _SectionHeader("About & Account", text),
      _GlassTile(
        icon: Icons.info_outline_rounded,
        title: "About RedConnect",
        subtitle: "Learn about our purpose and mission",
        onTap: () => Get.to(AboutDialog()),
      ),
      _GlassTile(
        icon: Icons.logout_rounded,
        title: "Sign Out",
        subtitle: "Log out from your account",
        onTap: ()  {
          HelperFunctions.signOutDialog(context, userController);
        },
      ),

      const SizedBox(height: 40),
      Divider(color: primary.withOpacity(0.3)),
      const SizedBox(height: 8),
      Center(
          child: Text("App Version 1.0.0",
              style: TextStyle(color: sub, fontSize: 12))),
      const SizedBox(height: 3),
      Center(
          child: Text("© 2025 RedConnect | All Rights Reserved",
              style:
                  TextStyle(color: sub.withOpacity(0.8), fontSize: 11))),
    ];
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  final Color color;
  const _SectionHeader(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: TextStyle(
          color: color.withOpacity(0.85),
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _GlassTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _GlassTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final sub = theme.getSubTextColor;
    final isDark = theme.isDarkMode.value;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.black.withOpacity(0.4)
              : Colors.white.withOpacity(0.75),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: primary.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(isDark ? 0.25 : 0.15),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withOpacity(0.18),
              ),
              child: Icon(icon, color: primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(
                          color: sub.withOpacity(0.9),
                          fontSize: 13,
                          height: 1.3)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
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
        final align1 = Alignment.lerp(
          const Alignment(-1, -0.8),
          const Alignment(1, 0.9),
          t,
        )!;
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
