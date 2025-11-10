import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:redconnect/controllers/location-controller.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/controllers/user-controller.dart';
import 'package:redconnect/screens/auth/sign-up/sign-up.dart';
import 'package:redconnect/screens/home/home.dart';
import 'package:redconnect/screens/user-account/create-account/create-account.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _shakeKey = GlobalKey<_ShakeWidgetState>();

  bool _obscure = true;
  bool _isSubmitting = false;
  late final AnimationController _bgController;

  final ThemeController themeController = Get.find<ThemeController>();
  final LocationController locationController = Get.put(LocationController());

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
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _shakeForm() => _shakeKey.currentState?.shake();

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) {
      _shakeForm();
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Signed in successfully!'),
          backgroundColor: themeController.getPrimaryColor,
        ),
      );


    final UserController userController = Get.find<UserController>();

    await userController.fetchUserData();

      // TODO: Navigate to your main/home screen here
      if (userController.isProfileComplete) {
       Get.offAll(() => const HomeScreen());
      } else {
        Get.offAll(const CreateAccountScreen());
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Authentication failed'),
          backgroundColor: themeController.getErrorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    locationController.getCurrentLocation();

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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: _ShakeWidget(
                    key: _shakeKey,
                    child: _CardSurface(
                      isDark: isDark,
                      primary: primary,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _BrandHeader(primary: primary),
                          const SizedBox(height: 16),
                          Text(
                            "Welcome back",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Sign in with your email to continue",
                            style: TextStyle(color: subTextColor, fontSize: 15),
                          ),
                          const SizedBox(height: 24),
                          Form(
                            key: _formKey,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            child: Column(
                              children: [
                                _LabeledField(
                                  label: "Email",
                                  color: textColor,
                                  
                                  child: TextFormField(
                                    controller: _emailCtrl,
                                    focusNode: _emailFocus,
                                    style: TextStyle(color: textColor),
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: fillColor,
                                      hintText: 'abc@xyz.com',
                                      prefixIcon: Icon(
                                        Icons.email,
                                        color: primary,
                                      ),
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
                                    onChanged: (_) => setState(() {}),
                                    validator: (v) {
                                      final value = v?.trim() ?? '';
                                      final emailRegex = RegExp(
                                        r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                      );
                                      if (value.isEmpty) {
                                        return 'Email is required';
                                      }
                                      if (!emailRegex.hasMatch(value)) {
                                        return 'Enter a valid email';
                                      }
                                      return null;
                                    },
                                    onFieldSubmitted: (_) =>
                                        _passwordFocus.requestFocus(),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _LabeledField(
                                  label: "Password",
                                  color: textColor,
                                  child: TextFormField(
                                    controller: _passwordCtrl,
                                    focusNode: _passwordFocus,
                                    style: TextStyle(color: textColor),
                                    obscureText: _obscure,
                                    obscuringCharacter: "•",
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: fillColor,
                                      hintText: '******',
                                      prefixIcon: Icon(
                                        Icons.lock,
                                        color: primary,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscure
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: subTextColor,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscure = !_obscure;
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
                                    validator: (v) {
                                      final value = v ?? '';
                                      if (value.isEmpty) {
                                        return 'Password is required';
                                      }
                                      if (value.length < 6) {
                                        return 'Minimum 6 characters';
                                      }
                                      return null;
                                    },
                                    onFieldSubmitted: (_) => _signIn(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () async {
                                      if (_emailCtrl.text.trim().isEmpty) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: const Text(
                                              'Enter your email first',
                                            ),
                                            backgroundColor:
                                                themeController.getErrorColor,
                                          ),
                                        );
                                        return;
                                      }
                                      try {
                                        await FirebaseAuth.instance
                                            .sendPasswordResetEmail(
                                              email: _emailCtrl.text.trim(),
                                            );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: const Text(
                                              'Password reset link sent',
                                            ),
                                            backgroundColor:
                                                themeController.getPrimaryColor,
                                          ),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(e.toString()),
                                            backgroundColor:
                                                themeController.getErrorColor,
                                          ),
                                        );
                                      }
                                    },
                                    child: Text(
                                      "Forgot Password?",
                                      style: TextStyle(color: primary),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  child: _isSubmitting
                                      ? const SizedBox(
                                          width: 26,
                                          height: 26,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            onPressed: _signIn,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: primary,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 16,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            child: const Text(
                                              "Sign In",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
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
                              Text(
                                "Don't have an account?",
                                style: TextStyle(color: subTextColor),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SignUpScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  "Create one",
                                  style: TextStyle(color: primary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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
        final x1 = Alignment(
          lerpDouble(-1, 1, t)!,
          lerpDouble(-0.8, 0.8, 1 - t)!,
        );
        final x2 = Alignment(lerpDouble(1, -1, t)!, lerpDouble(0.8, -0.6, t)!);

        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: x1,
              radius: 1.2,
              colors: [primary.withOpacity(isDark ? 0.18 : 0.14), background],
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

class _CardSurface extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final Color primary;
  const _CardSurface({
    required this.child,
    required this.isDark,
    required this.primary,
  });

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
  const _LabeledField({
    required this.label,
    required this.child,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: color,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _ShakeWidget extends StatefulWidget {
  final Widget child;
  const _ShakeWidget({super.key, required this.child});

  @override
  State<_ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<_ShakeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _offset;

  void shake() =>
      !_controller.isAnimating ? _controller.forward(from: 0) : null;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _offset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: -6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6, end: 0), weight: 2),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _offset,
    builder: (context, child) {
      return Transform.translate(
        offset: Offset(_offset.value, 0),
        child: child,
      );
    },
    child: widget.child,
  );
}
