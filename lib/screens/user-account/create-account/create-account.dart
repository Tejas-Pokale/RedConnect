import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/controllers/user-controller.dart';
import 'package:redconnect/helper/helper-functions.dart';
import 'package:redconnect/screens/home/home.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:redconnect/screens/user-account/create-account/step1_personal_details.dart';
import 'package:redconnect/screens/user-account/create-account/step2_medical_details.dart';
import 'package:redconnect/screens/user-account/create-account/step3_willingness.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountWizardState();
}

class _CreateAccountWizardState extends State<CreateAccountScreen>
    with SingleTickerProviderStateMixin {
  final _pageController = PageController();
  final ThemeController themeController = Get.find<ThemeController>();
  final UserController userController = Get.find<UserController>();

  int _currentPage = 0;
  bool _isSubmitting = false;

  // Step 1 controllers
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  String? _gender;
  String? _bloodGroup;
  DateTime? _dob;
  String _countryCode = "+91";

  // Step 2 controllers
  DateTime? _lastDonation;
  List<String> _diseases = [];
  bool _eligible = true;

  // Step 3 controllers
  bool _isDonor = false;
  List<String> _donationTypes = [];
  double _distance = 10;
  final TextEditingController _locationCtrl = TextEditingController();

  late final AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _prefillUserData();
  }

  void _prefillUserData() {
    final user = userController.currentUser.value;
    if (user == null) return;

    final profile = user.profile;
    final medical = user.medical;
    final donation = user.donation;

    // Step 1: Personal details
    _nameCtrl.text = profile.name ?? "";
    _cityCtrl.text = profile.city ?? "";
    _stateCtrl.text = profile.state ?? "";

    if (profile.phone != null && profile.phone!.isNotEmpty) {
      _countryCode = HelperFunctions.getCountryCodeISO(profile.phone!);
      _phoneCtrl.text = HelperFunctions.getNationalNumber(profile.phone!);
    } else {
      _countryCode = '+91';
      _phoneCtrl.text = '';
    }

    _gender = profile.gender;
    _bloodGroup = profile.bloodGroup;
    _dob = profile.dob != null ? DateTime.tryParse(profile.dob!) : null;

    // Step 2: Medical details
    _lastDonation = medical.lastDonationDate != null
        ? DateTime.tryParse(medical.lastDonationDate!)
        : null;
    _diseases = List<String>.from(medical.chronicDiseases ?? []);
    _eligible = medical.eligible ?? true;

    // Step 3: Willingness
    _isDonor = donation.isDonor ?? false;
    _donationTypes = List<String>.from(donation.types ?? []);
    _distance = donation.distancePreference ?? 10;
    _locationCtrl.text = donation.location ?? '';
  }

  @override
  void dispose() {
    _bgController.dispose();
    _pageController.dispose();
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    } else {
      _submit();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _submit() async {
    // Validation checks before submission
    if (_nameCtrl.text.trim().isEmpty) {
      _showSnack("Please enter your name.");
      return;
    }
    if (_gender == null || _gender!.isEmpty) {
      _showSnack("Please select your gender.");
      return;
    }
    if (_dob == null) {
      _showSnack("Please select your date of birth.");
      return;
    }
    if (_bloodGroup == null || _bloodGroup!.isEmpty) {
      _showSnack("Please select your blood group.");
      return;
    }
    if (_phoneCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().length < 10) {
      _showSnack("Please enter a valid phone number.");
      return;
    }
    if (_cityCtrl.text.trim().isEmpty) {
      _showSnack("Please enter your city.");
      return;
    }
    if (_stateCtrl.text.trim().isEmpty) {
      _showSnack("Please enter your state.");
      return;
    }
    if (_lastDonation == null) {
      _showSnack("Please select your last donation date.");
      return;
    }
    if (_locationCtrl.text.trim().isEmpty) {
      _showSnack("Please enter your location.");
      return;
    }

    setState(() => _isSubmitting = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnack(
        "You must be logged in to complete registration.",
        isError: true,
      );
      setState(() => _isSubmitting = false);
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        "uid": user.uid,
        "email": user.email,
        "profile": {
          "name": _nameCtrl.text.trim(),
          "gender": _gender,
          "dob": _dob?.toIso8601String(),
          "bloodGroup": _bloodGroup,
          "phone": "$_countryCode${_phoneCtrl.text.trim()}",
          "city": _cityCtrl.text.trim(),
          "state": _stateCtrl.text.trim(),
        },
        "medical": {
          "lastDonationDate": _lastDonation?.toIso8601String(),
          "chronicDiseases": _diseases,
          "eligible": _eligible,
        },
        "donation": {
          "isDonor": _isDonor,
          "types": _donationTypes,
          "distancePreference": _distance,
          "location": _locationCtrl.text,
        },
        "updatedAt": Timestamp.now(),
      }, SetOptions(merge: true));

      _showSnack("Profile updated successfully!", isSuccess: true);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      _showSnack("Error: $e", isError: true);
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showSnack(
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    final theme = themeController;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? theme.getErrorColor
            : isSuccess
            ? theme.getPrimaryColor
            : theme.getSubTextColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final primary = themeController.getPrimaryColor;
      final bg = themeController.getBackgroundColor;
      final textColor = themeController.getTextColor;
      final subTextColor = themeController.getSubTextColor;
      final isDark = themeController.isDarkMode.value;

      return Scaffold(
        backgroundColor: bg,
        body: Stack(
          children: [
            _AnimatedBackground(
              controller: _bgController,
              primary: primary,
              background: bg,
              isDark: isDark,
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: 3,
                    effect: WormEffect(
                      dotHeight: 10,
                      dotWidth: 10,
                      activeDotColor: primary,
                      dotColor: subTextColor.withOpacity(0.3),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (i) => setState(() => _currentPage = i),
                      children: [
                        Step1PersonalDetails(
                          nameCtrl: _nameCtrl,
                          cityCtrl: _cityCtrl,
                          stateCtrl: _stateCtrl,
                          phoneCtrl: _phoneCtrl,
                          countryCode: _countryCode,
                          gender: _gender,
                          bloodGroup: _bloodGroup,
                          dob: _dob,
                          onGenderChanged: (String v) =>
                              setState(() => _gender = v),
                          onDobChanged: (DateTime v) =>
                              setState(() => _dob = v),
                          onBloodChanged: (String v) =>
                              setState(() => _bloodGroup = v),
                          onCountryChanged: (String v) =>
                              setState(() => _countryCode = v),
                        ),
                        Step2MedicalDetails(
                          lastDonation: _lastDonation,
                          diseases: _diseases,
                          eligible: _eligible,
                          onDateChanged: (DateTime v) =>
                              setState(() => _lastDonation = v),
                          onDiseaseChanged: (List<String> v) =>
                              setState(() => _diseases = v),
                          onEligibleChanged: (bool v) =>
                              setState(() => _eligible = v),
                        ),
                        Step3Willingness(
                          isDonor: _isDonor,
                          donationTypes: _donationTypes,
                          distance: _distance,
                          locationCntl: _locationCtrl,
                          onDonorChanged: (bool v) =>
                              setState(() => _isDonor = v),
                          onTypeChanged: (List<String> v) =>
                              setState(() => _donationTypes = v),
                          onDistanceChanged: (double v) =>
                              setState(() => _distance = v),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_currentPage > 0)
                          TextButton(
                            onPressed: _prevPage,
                            child: Text(
                              "Back",
                              style: TextStyle(color: primary),
                            ),
                          ),
                        ElevatedButton(
                          onPressed: _isSubmitting ? null : _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _currentPage == 2 ? "Submit" : "Next",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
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
    final bleed = isDark
        ? primary.withOpacity(0.15)
        : primary.withOpacity(0.10);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final x1 = Alignment.lerp(
          const Alignment(-1, -0.8),
          const Alignment(1, 0.8),
          t,
        )!;
        final x2 = Alignment.lerp(
          const Alignment(1, 0.8),
          const Alignment(-1, -0.6),
          t,
        )!;

        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: x1,
              radius: 1.2,
              colors: [bleed, background],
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
