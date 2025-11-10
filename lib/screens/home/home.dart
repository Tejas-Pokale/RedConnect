import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:neopop/neopop.dart';
import 'package:redconnect/controllers/fcm-controller.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/controllers/user-controller.dart';
import 'package:redconnect/helper/helper-functions.dart';
import 'package:redconnect/screens/camp-details/camp-detail.dart';
import 'package:redconnect/screens/chats/chat-list/chat-list.dart';
import 'package:redconnect/screens/chats/chat-screen/chat.dart';
import 'package:redconnect/screens/donate-now/donate-now.dart';
import 'package:redconnect/screens/donation-history/donation-history.dart';
import 'package:redconnect/screens/notifications/notifications.dart';
import 'package:redconnect/screens/offer-help/offer-help.dart';
import 'package:redconnect/services/stream-service.dart';
import 'package:redconnect/widgets/home-drawer.dart';
import 'package:redconnect/widgets/sos-bottom-sheet.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ThemeController theme = Get.find<ThemeController>();
  final FCMController fcmController = Get.put(FCMController());
  final UserController userController = Get.find<UserController>();

  int _index = 0;

  final _pages = const [
    _HomePage(),
    ChatListScreen(),
    // _LeaderboardPage(),
    // _SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    fcmController.subscribeToDonationTopic('A+');
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bg = theme.getBackgroundColor;
      final primary = theme.getPrimaryColor;

      return Scaffold(
        backgroundColor: bg,
        drawer: const HomeDrawer(),
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: theme.getBottomNavBarColor,
          indicatorColor: primary.withOpacity(0.12),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
            // NavigationDestination(
            //   icon: Icon(Icons.emoji_events_outlined),
            //   selectedIcon: Icon(Icons.emoji_events),
            //   label: 'Leaders',
            // ),
            // NavigationDestination(
            //   icon: Icon(Icons.groups),
            //   selectedIcon: Icon(Icons.people_alt),
            //   label: 'Community',
            // ),
          ],
        ),
      );
    });
  }
}

// =============================================================
// HOME PAGE
// =============================================================
class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final userController = Get.find<UserController>();
      final theme = Get.find<ThemeController>();
      final primary = theme.getPrimaryColor;
      final text = theme.getTextColor;
      final sub = theme.getSubTextColor;
      final fill = theme.getFillColor;
      final isDark = theme.isDarkMode.value;

      final user = userController.currentUser.value!;
      final imageUrl = user?.profile.profileImageUrl ?? "";

      return CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Collapsible Header
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            backgroundColor: theme.getScaffoldBackgroundColor,
            elevation: 0,
            leading: Builder(
              builder: (context) => Builder(
                builder: (context) => InkWell(
                  onTap: () => Scaffold.of(context).openDrawer(),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor: primary.withOpacity(0.15),
                      child: ClipOval(
                        child: imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                                //key: ValueKey(imageUrl),
                                useOldImageOnUrlChange: true,
                                imageUrl: imageUrl, // cache-bust
                                width: 84,
                                height: 84,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Center(
                                  child: CircularProgressIndicator(
                                    color: primary,
                                    strokeWidth: 2,
                                  ),
                                ),
                                errorWidget: (context, url, error) => Icon(
                                  Icons.person,
                                  color: primary,
                                  size: 42,
                                ),
                              )
                            : Icon(Icons.person, color: primary, size: 30),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            centerTitle: true,
            title: Text(
              'RedConnect',
              style: TextStyle(color: text, fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  Get.to(NotificationsScreen());
                },
                icon: Icon(Icons.notifications_none, color: theme.getIconColor),
              ),
              const SizedBox(width: 6),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          primary.withOpacity(isDark ? 0.15 : 0.1),
                          theme.getBackgroundColor,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: (isDark ? Colors.black : Colors.white)
                                  .withOpacity(0.55),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: primary.withOpacity(0.1),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.emergency_share_rounded,
                                      color: primary,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        "Emergency Alert",
                                        style: TextStyle(
                                          color: text,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                NeoPopTiltedButton(
                                  isFloating: true,
                                  onTapUp: () {
                                    showSOSBottomSheet(
                                      context,
                                      userPhone: user.profile.phone ?? '',
                                      userBloodGroup:
                                          user.profile.bloodGroup ?? '',
                                    );
                                  },
                                  decoration: NeoPopTiltedButtonDecoration(
                                    color: ThemeController
                                        .lightThemeColors['errorColor'],
                                    plunkColor: ThemeController
                                        .lightThemeColors['errorColor'],
                                    shadowColor: ThemeController
                                        .lightThemeColors['errorColor']!
                                        .withOpacity(0.6),
                                    showShimmer: true,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 50,
                                      vertical: 14,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          color: theme.getOppositeColor,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Request Donation',
                                          style: TextStyle(
                                            color: theme.getOppositeColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            fontFamily: 'Gotham Black',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Instantly alerts nearby donors matching your blood group.",
                                  style: TextStyle(color: sub, fontSize: 12),
                                  textAlign: TextAlign.center,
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
            ),
          ),

          // Your Stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              child: Row(
                children: [
                  Text(
                    "Your Stats",
                    style: TextStyle(
                      color: text,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  //TextButton(onPressed: () {}, child: const Text("See all")),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 115,
              child: ListView(
                padding: const EdgeInsets.only(left: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  _AnimatedDonateNowCard(size: 90),
                  _StatCard(
                    title: "Total Donations",
                    value: user.donation.totalDonations.toString(),
                    icon: Icons.bloodtype_rounded,
                    onTap: () {
                      Get.to(DonationHistoryScreen());
                    },
                    clickable: true,
                  ),
                  _StatCard(
                    title: "People Helped",
                    value: user.donation.peopleHelped.toString(),
                    icon: Icons.groups_rounded,
                    onTap: () {
                      //Get.to(DonationHistoryScreen());
                    },
                  ),
                  _StatCard(
                    title: "Next Eligibility?",
                    value: HelperFunctions.checkBloodDonationEligibility(
                      DateTime.parse(
                        user.medical.lastDonationDate ??
                            DateTime.now().toIso8601String(),
                      ),
                    ),
                    icon: Icons.event_available_rounded,
                    onTap: () {
                      //Get.to(DonationHistoryScreen());
                    },
                  ),
                ],
              ),
            ),
          ),

          // Nearby Donors
          _SectionHeader(title: "Nearby Donors", onSeeMore: () {}),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 190,
              child: ListView.builder(
                padding: const EdgeInsets.only(left: 16, right: 8),
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (_, i) => _DonorCard(
                  name: ['Aarav', 'Priya', 'Rohan', 'Neha'][i % 4],
                  blood: ['A+', 'O-', 'B+', 'AB+'][i % 4],
                  distanceKm: [2.1, 4.7, 1.3, 6.5][i % 4],
                ),
              ),
            ),
          ),

          // People You Can Help
          _SectionHeader(title: "People You Can Help", onSeeMore: () {}),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: ListView.builder(
                padding: const EdgeInsets.only(left: 16, right: 8),
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (_, i) => _HelpRequestCard(
                  name: ['Riya', 'Sameer', 'Kavita', 'Aditya'][i % 4],
                  blood: ['O+', 'A-', 'B+', 'A+'][i % 4],
                  distanceKm: [1.8, 3.2, 2.6, 5.4][i % 4],
                  urgency: ['Critical', 'High', 'Moderate', 'Scheduled'][i % 4],
                  hospital: [
                    'City Hospital',
                    'LifeCare',
                    'Hope Clinic',
                    'RedCross',
                  ][i % 4],
                ),
              ),
            ),
          ),

          // Upcoming Camps
          _SectionHeader(title: "Upcoming Camps", onSeeMore: () {}),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: ListView.builder(
                padding: const EdgeInsets.only(left: 16, right: 8),
                scrollDirection: Axis.horizontal,
                itemCount: 4,
                itemBuilder: (_, i) => _CampCard(
                  title: [
                    'City Blood Drive',
                    'Community Camp',
                    'Hospital Mega Camp',
                  ][i % 3],
                  date: ['12 Nov', '20 Nov', '28 Nov'][i % 3],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      );
    });
  }
}

// =============================================================
// WIDGETS
// =============================================================

class _AnimatedDonateNowCard extends StatefulWidget {
  final double size;
  const _AnimatedDonateNowCard({required this.size});

  @override
  State<_AnimatedDonateNowCard> createState() => _AnimatedDonateNowCardState();
}

class _AnimatedDonateNowCardState extends State<_AnimatedDonateNowCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final opposite = theme.getOppositeColor;

    return ScaleTransition(
      scale: Tween(
        begin: 1.0,
        end: 1.07,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: GestureDetector(
        onTap: () {
          Get.to(() => const DonateNowScreen());
        },
        child: Container(
          margin: const EdgeInsets.only(right: 12),
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [primary, primary.withOpacity(0.7)],
            ),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.4),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              'DONATE\nNOW',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: opposite,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final bool clickable;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
    this.clickable = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final text = theme.getTextColor;
    final fill = theme.getFillColor;
    final primary = theme.getPrimaryColor;

    return GestureDetector(
      onTap: clickable ? onTap : null,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: fill.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primary.withOpacity(0.15)),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: primary),
                const Spacer(),
                Text(
                  title,
                  style: TextStyle(color: text, fontWeight: FontWeight.w600),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: text,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            if (clickable)
              Positioned(
                bottom: 4,
                right: 4,
                child: _AnimatedTapIndicator(color: primary),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedTapIndicator extends StatefulWidget {
  final Color color;
  const _AnimatedTapIndicator({required this.color});

  @override
  State<_AnimatedTapIndicator> createState() => _AnimatedTapIndicatorState();
}

class _AnimatedTapIndicatorState extends State<_AnimatedTapIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);

    _scale = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Icon(
        CupertinoIcons.arrow_up_right_diamond,
        color: widget.color.withOpacity(0.8),
        size: 20,
      ),
    );
  }
}

class _DonorCard extends StatelessWidget {
  final String name;
  final String blood;
  final double distanceKm;
  const _DonorCard({
    required this.name,
    required this.blood,
    required this.distanceKm,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final sub = theme.getSubTextColor;
    final fill = theme.getFillColor;

    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fill.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: primary.withOpacity(0.15),
                child: Text(
                  blood,
                  style: TextStyle(fontWeight: FontWeight.bold, color: primary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: text,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "${distanceKm.toStringAsFixed(1)} km away",
            style: TextStyle(color: sub, fontSize: 13),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final otherUserId =
                        '1r1MNo1FHwOWUSB5go8ii2OTcaB2'; // replace with actual UID
                    final channel = StreamService.client.channel(
                      'messaging',
                      extraData: {
                        'members': [
                          StreamService.client.state.currentUser!.id,
                          otherUserId,
                        ],
                      },
                    );
                    await channel.watch();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StreamChannel(
                          channel: channel,
                          child: const ChatScreen(),
                        ),
                      ),
                    );
                  },

                  icon: const Icon(Icons.chat, size: 16),
                  label: const Text("Chat"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary.withOpacity(0.12),
                    foregroundColor: primary,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    HelperFunctions.makePhoneCall('+919322740121');
                  },
                  icon: const Icon(Icons.call, size: 16),
                  label: const Text("Call"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HelpRequestCard extends StatelessWidget {
  final String name;
  final String blood;
  final double distanceKm;
  final String urgency;
  final String hospital;

  const _HelpRequestCard({
    required this.name,
    required this.blood,
    required this.distanceKm,
    required this.urgency,
    required this.hospital,
  });

  Color _urgencyColor(String urgency, Color base) {
    switch (urgency.toLowerCase()) {
      case 'critical':
        return Colors.redAccent;
      case 'high':
        return Colors.orangeAccent;
      case 'moderate':
        return base.withOpacity(0.8);
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final sub = theme.getSubTextColor;
    final fill = theme.getFillColor;

    return Container(
      width: 230,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fill.withOpacity(0.97),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _urgencyColor(
                  urgency,
                  primary,
                ).withOpacity(0.15),
                child: Text(
                  blood,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _urgencyColor(urgency, primary),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: text,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Hospital + distance
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  hospital,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: sub, fontSize: 13),
                ),
              ),
              Text(
                "${distanceKm.toStringAsFixed(1)} km",
                style: TextStyle(color: sub, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Urgency Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _urgencyColor(urgency, primary).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              urgency,
              style: TextStyle(
                color: _urgencyColor(urgency, primary),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),

          const Spacer(),

          // Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Get.to(
                      OfferHelpDetailsScreen(
                        name: name,
                        bloodGroup: blood,
                        urgency: urgency,
                        hospital: hospital,
                        phone: "+91 9876543210",
                        latitude: 19.0760,
                        longitude: 72.8777,
                        addedDate: '01/11/2025',
                        status: 'Pending',
                        message:
                            'My sister needs blood of type A+ urgently please help her.',
                        socialLink:
                            'https://www.linkedin.com/in/harshal-dudhe-33902a2b7',
                        verified: true,
                        videoUrl: 'https://youtu.be/mYkNcsEeGuQ',
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: const Text("Offer Help"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CampCard extends StatelessWidget {
  final String title;
  final String date;
  const _CampCard({required this.title, required this.date});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;

    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: theme.getFillColor.withOpacity(0.95),
        border: Border.all(color: primary.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              height: 90,
              color: primary.withOpacity(0.15),
              child: const Center(
                child: Icon(Icons.local_hospital_rounded, size: 40),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: text, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.event, size: 16, color: primary),
                    const SizedBox(width: 6),
                    Text(date, style: TextStyle(color: text)),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        Get.to(
                          Get.to(
                            () => CampDetailsScreen(
                              campName: "RedConnect Blood Donation Drive",
                              organizer: "Maharashtra Medical Foundation",
                              date: "18 Nov 2025",
                              time: "10:00 AM - 4:00 PM",
                              locationName: "Pune Central Mall, Shivajinagar",
                              latitude: 18.5308,
                              longitude: 73.8478,
                              contact: "+919876543210",
                              verified: true,
                              description:
                                  "Join our upcoming RedConnect Blood Donation Drive to make a life-saving difference! "
                                  "Certified doctors and medical staff will be present. Snacks and certificates provided "
                                  "to all donors. Let's unite for a healthier community.",
                              socialLink:
                                  "https://www.instagram.com/redconnect_official",
                              expectedDonors: 120,
                              collectedUnits: 84,
                              organizerUserId: "org_redconnect_01",
                              organizerUserName: "RedConnect Official",
                            ),
                          ),
                        );
                      },
                      child: const Text('Register'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeMore;
  const _SectionHeader({required this.title, required this.onSeeMore});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: theme.getTextColor,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const Spacer(),
            TextButton(onPressed: onSeeMore, child: const Text('See more')),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// PLACEHOLDER TABS
// =============================================================

class _ChatsCallsPage extends StatelessWidget {
  const _ChatsCallsPage();

  @override
  Widget build(BuildContext context) {
    final text = Get.find<ThemeController>().getTextColor;
    return Center(
      child: Text('Chats & Calls', style: TextStyle(color: text)),
    );
  }
}

class _LeaderboardPage extends StatelessWidget {
  const _LeaderboardPage();

  @override
  Widget build(BuildContext context) {
    final text = Get.find<ThemeController>().getTextColor;
    return Center(
      child: Text('Leaderboard', style: TextStyle(color: text)),
    );
  }
}

class _SettingsPage extends StatelessWidget {
  const _SettingsPage();

  @override
  Widget build(BuildContext context) {
    final text = Get.find<ThemeController>().getTextColor;
    return Center(
      child: Text('Settings', style: TextStyle(color: text)),
    );
  }
}
