import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:redconnect/services/stream-service.dart';
import 'package:redconnect/screens/chats/chat-screen/chat.dart';

class CampDetailsScreen extends StatefulWidget {
  final String campName;
  final String organizer;
  final String date;
  final String time;
  final String locationName;
  final double latitude;
  final double longitude;
  final String? description;
  final String? socialLink;
  final String contact;
  final bool verified;
  final int? expectedDonors;
  final int? collectedUnits;
  final String? organizerUserId;
  final String? organizerUserName;

  const CampDetailsScreen({
    super.key,
    required this.campName,
    required this.organizer,
    required this.date,
    required this.time,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.contact,
    this.description,
    this.socialLink,
    this.expectedDonors,
    this.collectedUnits,
    this.organizerUserId,
    this.organizerUserName,
    this.verified = false,
  });

  @override
  State<CampDetailsScreen> createState() => _CampDetailsScreenState();
}

class _CampDetailsScreenState extends State<CampDetailsScreen> {
  GoogleMapController? _mapController;
  bool _mapVisible = false;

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
        title: Text("Camp Details",
            style: TextStyle(color: text, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: text),
      ),
      body: Stack(
        children: [
          _AnimatedBackground(primary: primary, background: bg, isDark: isDark),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _campOverview(primary, text, sub),
                        if (widget.description?.trim().isNotEmpty ?? false) ...[
                          const SizedBox(height: 18),
                          _aboutSection(text, sub),
                        ],
                        if (widget.expectedDonors != null &&
                            widget.collectedUnits != null)
                          _campStats(primary, text),
                        const SizedBox(height: 18),
                        _mapSection(primary),
                        const SizedBox(height: 20),
                        _contactSection(primary, text),
                        if (widget.socialLink?.trim().isNotEmpty ?? false)
                          _socialLinkCard(primary, text, sub),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: ElevatedButton.icon(
                    onPressed: () => _toast("Registration feature coming soon"),
                    icon: const Icon(Icons.favorite_rounded),
                    label: const Text("Register to Donate"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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

  Widget _campOverview(Color primary, Color text, Color sub) {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.campName,
                    style: TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 20, color: text)),
              ),
              _chip(widget.verified ? "Verified" : "Unverified",
                  widget.verified ? Colors.lightBlueAccent : Colors.amber),
            ],
          ),
          const SizedBox(height: 8),
          _infoRow(Icons.event, "Date", widget.date, sub, text),
          _infoRow(Icons.access_time, "Time", widget.time, sub, text),
          _infoRow(Icons.location_on_rounded, "Location", widget.locationName, sub, text),
          _infoRow(Icons.badge_rounded, "Organizer", widget.organizer, sub, text),
        ],
      ),
    );
  }

  Widget _aboutSection(Color text, Color sub) => _cardContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("About the Camp",
                style: TextStyle(
                    color: text, fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            Text(widget.description!,
                style: TextStyle(color: sub, height: 1.4, fontSize: 14)),
          ],
        ),
      );

  Widget _campStats(Color primary, Color text) {
    final progress = widget.collectedUnits! / widget.expectedDonors!.clamp(1, double.infinity);
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Camp Progress",
              style: TextStyle(
                  color: text, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: primary.withOpacity(0.2),
            color: primary,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 10),
          Text(
            "${widget.collectedUnits} / ${widget.expectedDonors} Units Collected",
            style: TextStyle(color: text, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _mapSection(Color primary) {
    return VisibilityDetector(
      key: const Key('camp-map'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.2 && !_mapVisible) {
          setState(() => _mapVisible = true);
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: !_mapVisible
            ? Container(
                height: 250,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: primary.withOpacity(0.05)),
                child: const Center(child: CircularProgressIndicator()))
            : Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      height: 250,
                      child: GoogleMap(
                        mapType: MapType.normal,
                        initialCameraPosition: CameraPosition(
                          target: LatLng(widget.latitude, widget.longitude),
                          zoom: 14,
                        ),
                        markers: {
                          Marker(
                            markerId: const MarkerId('camp_loc'),
                            position: LatLng(widget.latitude, widget.longitude),
                            infoWindow: InfoWindow(
                                title: widget.locationName,
                                snippet: widget.organizer),
                          ),
                        },
                        zoomControlsEnabled: false,
                        onMapCreated: (c) => _mapController = c,
                        gestureRecognizers: {
                          Factory<OneSequenceGestureRecognizer>(
                              () => EagerGestureRecognizer())
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Column(
                      children: [
                        _mapButton(Icons.add, () {
                          _mapController?.animateCamera(CameraUpdate.zoomIn());
                        }),
                        const SizedBox(height: 8),
                        _mapButton(Icons.remove, () {
                          _mapController?.animateCamera(CameraUpdate.zoomOut());
                        }),
                        const SizedBox(height: 8),
                        _mapButton(Icons.map_outlined, () async {
                          final uri = Uri.parse(
                              "https://www.google.com/maps/search/?api=1&query=${widget.latitude},${widget.longitude}");
                          if (!await launchUrl(uri,
                              mode: LaunchMode.externalApplication)) {
                            _toast("Could not open Google Maps");
                          }
                        }),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _contactSection(Color primary, Color text) => _cardContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Organizer Contact",
                style: TextStyle(
                    color: text, fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: ElevatedButton.icon(
                  onPressed: () =>
                      launchUrl(Uri(scheme: 'tel', path: widget.contact)),
                  icon: const Icon(Icons.call),
                  label: const Text("Call"),
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.green),
                )),
                const SizedBox(width: 10),
                Expanded(
                    child: ElevatedButton.icon(
                  onPressed: () =>
                      launchUrl(Uri(scheme: 'sms', path: widget.contact)),
                  icon: const Icon(Icons.sms),
                  label: const Text("SMS"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent),
                )),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: widget.organizerUserId == null ? null : _startInAppChat,
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              label: const Text("Chat with Organizer"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46)),
            ),
          ],
        ),
      );

  Widget _socialLinkCard(Color primary, Color text, Color sub) {
    final link = widget.socialLink!;
    return _cardContainer(
      child: Row(
        children: [
          Icon(Icons.link_rounded, color: primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(link,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: text, fontSize: 13)),
          ),
          IconButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: link));
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Link copied")));
            },
            icon: Icon(Icons.copy_rounded, color: primary),
          ),
          IconButton(
            onPressed: () async {
              final uri = Uri.parse(link);
              if (!await launchUrl(uri,
                  mode: LaunchMode.externalApplication)) {
                _toast("Unable to open link");
              }
            },
            icon: Icon(Icons.open_in_new_rounded, color: primary),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
    );
  }

  Widget _cardContainer({required Widget child}) {
    final theme = Get.find<ThemeController>();
    final isDark = theme.isDarkMode.value;
    final primary = theme.getPrimaryColor;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.black : Colors.white).withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
              color: primary.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: child,
    );
  }

  Widget _infoRow(
          IconData icon, String label, String value, Color sub, Color text) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, size: 18, color: sub),
          const SizedBox(width: 10),
          Text("$label: ",
              style: TextStyle(color: sub, fontWeight: FontWeight.w600)),
          Expanded(
              child: Text(value,
                  style: TextStyle(color: text, fontWeight: FontWeight.w500))),
        ]),
      );

  Widget _mapButton(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.black87, size: 20),
        ),
      );

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _startInAppChat() async {
    try {
      final me = StreamService.client.state.currentUser;
      if (me == null) return _toast("Chat user not connected");
      final otherId = widget.organizerUserId!;
      final channel = StreamService.client
          .channel('messaging', extraData: {'members': [me.id, otherId]});
      await channel.watch();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) =>
                StreamChannel(channel: channel, child: const ChatScreen())),
      );
    } catch (e) {
      _toast("Unable to open chat");
    }
  }
}

// Reusing your glowing animated background from previous screen
class _AnimatedBackground extends StatefulWidget {
  final Color primary;
  final Color background;
  final bool isDark;

  const _AnimatedBackground(
      {required this.primary, required this.background, required this.isDark});

  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AnimatedBackgroundPainter(
        controller: _controller,
        primary: widget.primary,
        background: widget.background,
        isDark: widget.isDark,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _AnimatedBackgroundPainter extends CustomPainter {
  final AnimationController controller;
  final Color primary;
  final Color background;
  final bool isDark;

  _AnimatedBackgroundPainter({
    required this.controller,
    required this.primary,
    required this.background,
    required this.isDark,
  }) : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final bleed = isDark ? primary.withOpacity(0.18) : primary.withOpacity(0.12);
    final t = controller.value;
    final offset =
        Offset(size.width * (0.2 + 0.6 * t), size.height * (0.2 + 0.6 * (1 - t)));

    final bgPaint = Paint()..color = background;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gradient = RadialGradient(
      center: Alignment(offset.dx / size.width * 2 - 1,
          offset.dy / size.height * 2 - 1),
      radius: 1.0,
      colors: [bleed, background],
    );
    final rect = Offset.zero & size;
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    final secondaryOffset =
        Offset(size.width * (0.8 - 0.5 * t), size.height * (0.3 + 0.5 * t));
    final secondary = Paint()
      ..shader = RadialGradient(
        center: Alignment(secondaryOffset.dx / size.width * 2 - 1,
            secondaryOffset.dy / size.height * 2 - 1),
        radius: 1.2,
        colors: [bleed.withOpacity(0.5), Colors.transparent],
      ).createShader(rect);
    canvas.drawRect(rect, secondary);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
