import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/screens/auth/sign-in/sign-in.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _isSubmitting = false;

  late final AnimationController _bgController;
  final ThemeController themeController = Get.find<ThemeController>();

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Account created successfully!'),
          backgroundColor: themeController.getPrimaryColor,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "Registration failed."),
          backgroundColor: themeController.getErrorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final primary = themeController.getPrimaryColor;
      final bg = themeController.getBackgroundColor;
      final textColor = themeController.getTextColor;
      final subTextColor = themeController.getSubTextColor;
      final fillColor = themeController.getFillColor;
      final isDark = themeController.isDarkMode.value;

      return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: bg,
        body: Stack(
          children: [
            _AnimatedBrandBackground(
              controller: _bgController,
              primary: primary,
              isDark: isDark,
              background: bg,
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: _CardSurface(
                    isDark: isDark,
                    primary: primary,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _BrandHeader(primary: primary),
                        const SizedBox(height: 16),
                        Text(
                          "Create Account",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Register using your email and password",
                          style: TextStyle(color: subTextColor, fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            children: [
                              _LabeledField(
                                label: "Email",
                                color: textColor,
                                child: TextFormField(
                                  controller: _emailCtrl,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: fillColor,
                                    hintText: 'abc@xyz.com',
                                    prefixIcon:
                                        Icon(Icons.email, color: primary),
                                    suffixIcon: _emailCtrl.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.clear),
                                            color: subTextColor,
                                            onPressed: () {
                                              _emailCtrl.clear();
                                              setState(() {});
                                            },
                                          )
                                        : null,
                                     enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: primary.withOpacity(0.2),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(color: primary),
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                  ),
                                  style: TextStyle(color: textColor),
                                  onChanged: (_) => setState(() {}),
                                  validator: (v) {
                                    final value = v?.trim() ?? '';
                                    final emailRegex = RegExp(
                                        r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
                                    if (value.isEmpty) {
                                      return 'Email is required';
                                    }
                                    if (!emailRegex.hasMatch(value)) {
                                      return 'Enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              _LabeledField(
                                label: "Password",
                                color: textColor,
                                child: TextFormField(
                                  controller: _passwordCtrl,
                                  obscureText: _obscure1,
                                  obscuringCharacter: "•",
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: fillColor,
                                    hintText: '******',
                                    prefixIcon:
                                        Icon(Icons.lock, color: primary),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscure1
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                        color: subTextColor,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscure1 = !_obscure1;
                                        });
                                      },
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: primary.withOpacity(0.2),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(color: primary),
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                  ),
                                  style: TextStyle(color: textColor),
                                  validator: (v) {
                                    final value = v ?? '';
                                    if (value.isEmpty) {
                                      return 'Password is required';
                                    }
                                    if (value.length < 6) {
                                      return 'At least 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              _LabeledField(
                                label: "Confirm Password",
                                color: textColor,
                                child: TextFormField(
                                  controller: _confirmCtrl,
                                  obscureText: _obscure2,
                                  obscuringCharacter: "•",
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: fillColor,
                                    hintText: '******',
                                    prefixIcon:
                                        Icon(Icons.lock_outline, color: primary),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscure2
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                        color: subTextColor,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscure2 = !_obscure2;
                                        });
                                      },
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: primary.withOpacity(0.2),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(color: primary),
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                  ),
                                  style: TextStyle(color: textColor),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Please confirm your password';
                                    }
                                    if (v != _passwordCtrl.text) {
                                      return 'Passwords do not match';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 24),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: 26,
                                        height: 26,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: _signUp,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: primary,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 16),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: const Text(
                                            "Sign Up",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Already have an account?",
                                style: TextStyle(color: subTextColor)),
                            TextButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SignInScreen(),
                                  ),
                                );
                              },
                              child: Text("Sign In",
                                  style: TextStyle(color: primary)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _AnimatedBrandBackground extends StatelessWidget {
  final AnimationController controller;
  final Color primary;
  final bool isDark;
  final Color background;
  const _AnimatedBrandBackground({
    required this.controller,
    required this.primary,
    required this.isDark,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    final bleed = isDark ? const Color(0xFF004D40) : const Color(0xFFB2DFDB);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final x1 =
            Alignment(lerpDouble(-1, 1, t)!, lerpDouble(-0.8, 0.8, 1 - t)!);
        final x2 =
            Alignment(lerpDouble(1, -1, t)!, lerpDouble(0.8, -0.6, t)!);

        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: x1,
              radius: 1.2,
              colors: [
                primary.withOpacity(isDark ? 0.18 : 0.14),
                background,
              ],
            ),
          ),
          child: Align(
            alignment: x2,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bleed.withOpacity(isDark ? 0.18 : 0.20),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CardSurface extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final Color primary;
  const _CardSurface(
      {required this.child, required this.isDark, required this.primary});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: (isDark ? Colors.black : Colors.white).withOpacity(0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primary.withOpacity(0.15)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final Color color;
  const _LabeledField(
      {required this.label, required this.child, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontWeight: FontWeight.w700, color: color, fontSize: 14)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _BrandHeader extends StatelessWidget {
  final Color primary;
  const _BrandHeader({required this.primary});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Hero(
          tag: 'redconnect.logo',
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: primary.withOpacity(0.35)),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.bloodtype, color: primary, size: 36),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "RedConnect",
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ],
    );
  }
}
