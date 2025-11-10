import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:neopop/neopop.dart';
import 'package:redconnect/controllers/location-controller.dart';
import 'package:redconnect/controllers/theme-controller.dart';

class DonateNowScreen extends StatefulWidget {
  const DonateNowScreen({super.key});

  @override
  State<DonateNowScreen> createState() => _DonateNowScreenState();
}

class _DonateNowScreenState extends State<DonateNowScreen>
    with SingleTickerProviderStateMixin {
  final ThemeController theme = Get.find<ThemeController>();
  final LocationController locationController = Get.put(LocationController());

  bool showForm = false;
  bool consentGiven = false;
  bool healthyCondition = false;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final TextEditingController addressCtrl = TextEditingController();

  bool isSubmitting = false;
  late final AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showIntroSheet());
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  void _showIntroSheet() {
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final sub = theme.getSubTextColor;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: theme.getFillColor.withOpacity(0.85),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite_rounded, size: 40, color: primary),
                const SizedBox(height: 12),
                Text("Become a donor from home",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: text)),
                const SizedBox(height: 10),
                Text(
                  "A licensed medical partner will visit your location at your preferred time. The process is safe, verified, and impactful.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: sub, fontSize: 14),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: NeoPopTiltedButton(
                        isFloating: true,
                        onTapUp: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        decoration: NeoPopTiltedButtonDecoration(
                          color: Colors.grey.shade400,
                          plunkColor: Colors.grey.shade500,
                          shadowColor: Colors.black.withOpacity(0.3),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Center(child: Text("Cancel")),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: NeoPopTiltedButton(
                        isFloating: true,
                        onTapUp: () {
                          Navigator.pop(context);
                          setState(() => showForm = true);
                        },
                        decoration: NeoPopTiltedButtonDecoration(
                          color: primary,
                          plunkColor: primary,
                          shadowColor: primary.withOpacity(0.5),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Center(
                            child: Text(
                              "Proceed",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      builder: (context, child) => Theme(
        data: Theme.of(context)
            .copyWith(colorScheme: ColorScheme.light(primary: theme.getPrimaryColor)),
        child: child!,
      ),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context)
            .copyWith(colorScheme: ColorScheme.light(primary: theme.getPrimaryColor)),
        child: child!,
      ),
    );
    if (time != null) {
      setState(() {
        selectedDate = date;
        selectedTime = time;
      });
    }
  }

  Future<void> _confirmDonation() async {
    if (!consentGiven || !healthyCondition || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please complete all fields before confirming."),
          backgroundColor: theme.getErrorColor,
        ),
      );
      return;
    }
    setState(() => isSubmitting = true);
    try {
      final userAddress = addressCtrl.text.trim().isNotEmpty
          ? addressCtrl.text.trim()
          : locationController.currentAddress.value;

      final dateTime = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        selectedTime?.hour ?? 10,
        selectedTime?.minute ?? 0,
      );

      await FirebaseFirestore.instance.collection('donations').add({
        "userId": "sample_user_id",
        "preferredDateTime": dateTime.toIso8601String(),
        "address": userAddress,
        "consent": consentGiven,
        "healthyCondition": healthyCondition,
        "status": "pending",
        "createdAt": Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Donation request submitted successfully!"),
          backgroundColor: theme.getPrimaryColor,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: theme.getErrorColor,
        ),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = theme.getBackgroundColor;
    final text = theme.getTextColor;
    final sub = theme.getSubTextColor;
    final fill = theme.getFillColor;
    final primary = theme.getPrimaryColor;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text("Schedule Donation", style: TextStyle(color: text)),
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: text),
      ),
      body: Stack(
        children: [
          _AnimatedBackground(
              controller: _bgController,
              primary: primary,
              background: bg,
              isDark: theme.isDarkMode.value),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: !showForm
                ? const SizedBox()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _frostedCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionHeader("Preferred Date & Time", Icons.event),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _pickDateTime,
                                      icon: const Icon(Icons.calendar_today_rounded,
                                          size: 18),
                                      label: Text(selectedDate == null
                                          ? "Choose Date"
                                          : DateFormat.yMMMd()
                                              .format(selectedDate!)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _pickDateTime,
                                      icon: const Icon(Icons.access_time, size: 18),
                                      label: Text(selectedTime == null
                                          ? "Choose Time"
                                          : selectedTime!.format(context)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        _frostedCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionHeader("Donation Location", Icons.location_on),
                              const SizedBox(height: 10),
                              Obx(() {
                                final addr = locationController.currentAddress.value;
                                final loading = locationController.isLoading.value;
                                return Column(
                                  children: [
                                    TextField(
                                      controller: addressCtrl,
                                      decoration: InputDecoration(
                                        hintText: addr.isEmpty
                                            ? "Tap location icon to autofill"
                                            : addr,
                                        filled: true,
                                        fillColor: fill,
                                        suffixIcon: IconButton(
                                          icon: Icon(Icons.my_location, color: primary),
                                          onPressed: () =>
                                              locationController.getCurrentLocation(),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      style: TextStyle(color: text),
                                    ),
                                    if (loading)
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: LinearProgressIndicator(color: primary),
                                      ),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                        _frostedCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionHeader("Health & Consent", Icons.health_and_safety),
                              const SizedBox(height: 10),
                              SwitchListTile(
                                title:
                                    const Text("I’m currently healthy for donation"),
                                value: healthyCondition,
                                onChanged: (v) =>
                                    setState(() => healthyCondition = v),
                                activeColor: primary,
                                secondary: const Icon(Icons.favorite,
                                    color: Colors.redAccent),
                              ),
                              SwitchListTile(
                                title: const Text(
                                    "I consent to share details with medical staff"),
                                value: consentGiven,
                                onChanged: (v) =>
                                    setState(() => consentGiven = v),
                                activeColor: primary,
                                secondary: const Icon(Icons.verified_user_outlined,
                                    color: Colors.green),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        NeoPopTiltedButton(
                          isFloating: true,
                          onTapUp: isSubmitting ? null : _confirmDonation,
                          decoration: NeoPopTiltedButtonDecoration(
                            color: primary,
                            plunkColor: primary,
                            shadowColor: primary.withOpacity(0.5),
                            showShimmer: true,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: isSubmitting
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text("Confirm Donation",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _frostedCard({required Widget child}) {
    final primary = theme.getPrimaryColor;
    final isDark = theme.isDarkMode.value;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            (isDark ? Colors.black : Colors.white).withOpacity(0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primary.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    final text = theme.getTextColor;
    final primary = theme.getPrimaryColor;
    return Row(
      children: [
        Icon(icon, color: primary, size: 20),
        const SizedBox(width: 6),
        Text(title,
            style: TextStyle(
                color: text, fontWeight: FontWeight.w700, fontSize: 16)),
      ],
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
    final bleed = isDark ? primary.withOpacity(0.15) : primary.withOpacity(0.10);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final x1 = Alignment.lerp(const Alignment(-1, -0.8), const Alignment(1, 0.8), t)!;
        final x2 = Alignment.lerp(const Alignment(1, 0.8), const Alignment(-1, -0.6), t)!;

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
