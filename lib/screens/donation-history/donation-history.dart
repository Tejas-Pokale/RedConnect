import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/models/user-donation.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DonationHistoryScreen extends StatefulWidget {
  const DonationHistoryScreen({super.key});

  @override
  State<DonationHistoryScreen> createState() => _DonationHistoryScreenState();
}

class _DonationHistoryScreenState extends State<DonationHistoryScreen>
    with SingleTickerProviderStateMixin {
  final ThemeController theme = Get.find<ThemeController>();
  late final AnimationController _bgController;

  RxBool isLoading = true.obs;
  RxString errorMessage = ''.obs;
  RxList<UserDonation> donations = <UserDonation>[].obs;

  @override
  void initState() {
    super.initState();
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..repeat(reverse: true);
    _fetchDonationHistory();
  }

  Future<void> _fetchDonationHistory() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        throw Exception("User not logged in");
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('UserDonations')
          .doc(uid)
          .collection('Donations')
          .orderBy('donationDate', descending: true)
          .get();

      donations.value =
          snapshot.docs.map((e) => UserDonation.fromFirestore(e)).toList();
      isLoading.value = false;
    } catch (e) {
      errorMessage.value = "Failed to load donation history.";
      isLoading.value = false;
    }
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = theme.getTextColor;
    final primary = theme.getPrimaryColor;
    final bg = theme.getBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text("Donation History", style: TextStyle(color: text)),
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
          Obx(() {
            if (isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (errorMessage.isNotEmpty) {
              return Center(
                child: Text(
                  errorMessage.value,
                  style: TextStyle(color: text, fontSize: 16),
                ),
              );
            }

            if (donations.isEmpty) {
              return Center(
                child: Text(
                  "No donation records yet.\nStart your journey of saving lives!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: text.withOpacity(0.7),
                      fontSize: 16,
                      fontWeight: FontWeight.w500),
                ),
              );
            }

            // ✅ Data loaded successfully
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _statsOverview(),
                  const SizedBox(height: 20),
                  Text("Donation Timeline",
                      style: TextStyle(
                          color: text,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                  const SizedBox(height: 10),
                  ..._buildTimeline(),
                  const SizedBox(height: 26),
                  Text("Achievements",
                      style: TextStyle(
                          color: text,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                  const SizedBox(height: 10),
                  _buildBadges(),
                  const SizedBox(height: 28),
                  _healthTipSection(),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _statsOverview() {
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final isDark = theme.isDarkMode.value;

    int totalDonations = donations.length;
    int totalLives = donations.fold(0, (sum, d) => sum + (d.peopleHelped));
    int totalVolume = donations.fold(0, (sum, d) => sum + (d.volume ?? 0));

    final statCards = [
      {"title": "Total Donations", "value": "$totalDonations"},
      {"title": "Lives Saved", "value": "$totalLives"},
      {"title": "Total Volume", "value": "${totalVolume} ml"},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.black : Colors.white).withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: statCards
            .map(
              (e) => Column(
                children: [
                  Text(e["value"]!,
                      style: TextStyle(
                          color: primary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  Text(e["title"]!,
                      style: TextStyle(color: text, fontSize: 13)),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  List<Widget> _buildTimeline() {
    final text = theme.getTextColor;
    final primary = theme.getPrimaryColor;
    final fill = theme.getFillColor;
    final sub = theme.getSubTextColor;

    return donations.map((donation) {
      final isLast = donation == donations.last;
      return TimelineTile(
        alignment: TimelineAlign.start,
        isLast: isLast,
        indicatorStyle: IndicatorStyle(
          width: 24,
          color:
              donation.isVerified ? primary : Colors.amberAccent.shade700,
          iconStyle: IconStyle(
            color: Colors.white,
            iconData:
                donation.isVerified ? Icons.check : Icons.pending,
          ),
        ),
        beforeLineStyle: LineStyle(color: primary.withOpacity(0.3), thickness: 2),
        endChild: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: fill.withOpacity(0.9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: primary.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(donation.donationType,
                  style: TextStyle(
                      color: text, fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.place, size: 16, color: sub),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(donation.location,
                      style: TextStyle(color: sub, fontSize: 13)),
                ),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                Icon(Icons.event, size: 16, color: sub),
                const SizedBox(width: 4),
                Text(
                    "${donation.donationDate.day} "
                    "${_monthName(donation.donationDate.month)} "
                    "${donation.donationDate.year}",
                    style: TextStyle(color: sub, fontSize: 13)),
                const Spacer(),
                Chip(
                  label: Text(donation.status,
                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                  backgroundColor:
                      donation.isVerified ? primary : Colors.amber,
                ),
              ]),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text("Helped ${donation.peopleHelped} people",
                      style: TextStyle(color: text, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: donation.certificateUrl != null
                        ? () {
                            // open certificate
                          }
                        : null,
                    icon: const Icon(Icons.picture_as_pdf, size: 16),
                    label: const Text("Certificate"),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  Widget _buildBadges() {
    final text = theme.getTextColor;
    final primary = theme.getPrimaryColor;
    final fill = theme.getFillColor;

    final badges = [
      {"name": "First Drop", "icon": Icons.water_drop_rounded, "unlocked": donations.isNotEmpty},
      {"name": "Regular Donor", "icon": Icons.favorite, "unlocked": donations.length >= 3},
      {"name": "Hero of Humanity", "icon": Icons.shield_rounded, "unlocked": donations.length >= 5},
    ];

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: badges.length,
        itemBuilder: (_, i) {
          final b = badges[i];
          final unlocked = b["unlocked"] as bool;

          return Container(
            width: 100,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: fill.withOpacity(0.85),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: unlocked ? primary : primary.withOpacity(0.2)),
              boxShadow: unlocked
                  ? [
                      BoxShadow(
                          color: primary.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4))
                    ]
                  : [],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(b["icon"] as IconData?,
                    color: unlocked ? primary : Colors.grey, size: 30),
                const SizedBox(height: 6),
                Text(b["name"].toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: unlocked ? text : Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _healthTipSection() {
    final sub = theme.getSubTextColor;
    final primary = theme.getPrimaryColor;

    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: primary.withOpacity(0.2)),
          color: primary.withOpacity(0.1),
        ),
        child: AnimatedTextKit(
          repeatForever: true,
          animatedTexts: [
            FadeAnimatedText("💡 Stay hydrated before every donation.",
                textStyle: TextStyle(color: sub, fontSize: 14)),
            FadeAnimatedText("💪 Eat iron-rich food to recover faster.",
                textStyle: TextStyle(color: sub, fontSize: 14)),
            FadeAnimatedText("🧘 Avoid alcohol 24 hours before donating.",
                textStyle: TextStyle(color: sub, fontSize: 14)),
          ],
        ),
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
    final bleed = isDark ? primary.withOpacity(0.15) : primary.withOpacity(0.10);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final x1 =
            Alignment.lerp(const Alignment(-1, -0.8), const Alignment(1, 0.8), t)!;
        final x2 =
            Alignment.lerp(const Alignment(1, 0.8), const Alignment(-1, -0.6), t)!;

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
