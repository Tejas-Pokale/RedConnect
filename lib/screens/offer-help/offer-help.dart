import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:visibility_detector/visibility_detector.dart';

// Chat
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:redconnect/services/stream-service.dart';
import 'package:redconnect/screens/chats/chat-screen/chat.dart';

class OfferHelpDetailsScreen extends StatefulWidget {
  final String name;
  final String bloodGroup;
  final String urgency;
  final String hospital;
  final String phone;
  final double latitude;
  final double longitude;

  final bool verified;
  final String? message;
  final String? videoUrl;
  final String? socialLink;
  final String addedDate;
  final String status;
  final String? needyUserId;
  final String? needyUserName;
  final String? gender;
  final int? age;
  final String? address;

  const OfferHelpDetailsScreen({
    super.key,
    required this.name,
    required this.bloodGroup,
    required this.urgency,
    required this.hospital,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.addedDate,
    required this.status,
    this.verified = false,
    this.message,
    this.videoUrl,
    this.socialLink,
    this.needyUserId,
    this.needyUserName,
    this.gender,
    this.age,
    this.address,
  });

  @override
  State<OfferHelpDetailsScreen> createState() => _OfferHelpDetailsScreenState();
}

class _OfferHelpDetailsScreenState extends State<OfferHelpDetailsScreen> {
  GoogleMapController? _mapController;
  bool _mapVisible = false;
  bool _showPlayer = false;
  YoutubePlayerController? _ytController;
  String? _ytId;

  @override
  void initState() {
    super.initState();

    if (widget.videoUrl != null && widget.videoUrl!.trim().isNotEmpty) {
      _ytId = YoutubePlayer.convertUrlToId(widget.videoUrl!.trim());
      if (_ytId != null) {
        _ytController = YoutubePlayerController(
          initialVideoId: _ytId!,
          flags: const YoutubePlayerFlags(
            autoPlay: false,
            mute: false,
            enableCaption: false,
            forceHD: true,
            controlsVisibleAtStart: true,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _ytController?.dispose();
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
    final urgencyColor = _getUrgencyColor(widget.urgency, primary);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text("Help Request",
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
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _topMotivationAndStatus(
                          text: text,
                          sub: sub,
                          primary: primary,
                          urgencyColor: urgencyColor,
                        ),
                        const SizedBox(height: 14),
                        _mainInfoCard(text, sub, urgencyColor, primary),
                        if (widget.message?.trim().isNotEmpty ?? false) ...[
                          const SizedBox(height: 18),
                          _messageCard(text, primary),
                        ],
                        if (_ytId != null) ...[
                          const SizedBox(height: 18),
                          _videoSection(text, primary),
                        ],
                        if (widget.socialLink?.trim().isNotEmpty ?? false) ...[
                          const SizedBox(height: 18),
                          _socialProofCard(text, sub, primary),
                        ],
                        const SizedBox(height: 18),
                        _personalDetailsCard(text, sub, primary),
                        const SizedBox(height: 18),
                        _lazyMapSection(primary),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: _contactOptions(text, primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- UI Components ----------

  Widget _topMotivationAndStatus({
    required Color text,
    required Color sub,
    required Color primary,
    required Color urgencyColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Be the reason someone smiles today ❤️ Your small help can save a life.",
          style: TextStyle(color: sub, fontSize: 15, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _chip(
                widget.verified ? "Verified" : "Unverified",
                widget.verified ? Colors.lightBlueAccent : Colors.amber,
                icon: widget.verified ? Icons.verified : Icons.help_outline,
              ),
              const SizedBox(width: 8),
              _chip("Added: ${widget.addedDate}", primary.withOpacity(0.25),
                  textColor: text, icon: Icons.calendar_month),
              const SizedBox(width: 8),
              _chip("Status: ${widget.status}",
                  urgencyColor.withOpacity(0.25),
                  textColor: urgencyColor,
                  icon: Icons.timelapse),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, Color color,
      {Color? textColor, IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(icon, size: 14, color: textColor ?? Colors.white),
            ),
          Text(label,
              style: TextStyle(
                color: textColor ?? Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              )),
        ],
      ),
    );
  }

  Widget _mainInfoCard(Color text, Color sub, Color urgencyColor, Color primary) {
    return _cardContainer(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: urgencyColor.withOpacity(0.15),
            child: Text(widget.bloodGroup,
                style: TextStyle(
                    color: urgencyColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(widget.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: text,
                            fontWeight: FontWeight.w800,
                            fontSize: 18)),
                  ),
                  if (widget.verified)
                    const Icon(Icons.verified_rounded,
                        color: Colors.lightBlueAccent, size: 18),
                ]),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.local_hospital_rounded, size: 16, color: sub),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(widget.hospital,
                          style: TextStyle(color: sub, fontSize: 14),
                          overflow: TextOverflow.ellipsis),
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

  Widget _messageCard(Color text, Color primary) => _cardContainer(
        child: Row(
          children: [
            Icon(Icons.message_rounded, color: primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(widget.message!,
                  style: TextStyle(color: text, fontSize: 14, height: 1.35)),
            ),
          ],
        ),
      );

  Widget _videoSection(Color text, Color primary) {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.videocam_rounded, color: primary),
            const SizedBox(width: 8),
            Text("Video proof",
                style: TextStyle(
                    color: text, fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          const SizedBox(height: 10),
          !_showPlayer
              ? GestureDetector(
                  onTap: () => setState(() => _showPlayer = true),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      YoutubePlayer.getThumbnail(videoId: _ytId!),
                      fit: BoxFit.cover,
                      height: 200,
                      width: double.infinity,
                    ),
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: YoutubePlayer(
                    controller: _ytController!,
                    showVideoProgressIndicator: true,
                    progressIndicatorColor: primary,
                  ),
                ),
        ],
      ),
    );
  }

  Widget _socialProofCard(Color text, Color sub, Color primary) {
    final link = widget.socialLink!.trim();
    Uri? uri;
    try {
      uri = Uri.parse(link);
    } catch (_) {
      uri = null;
    }

    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.link_rounded, color: primary),
            const SizedBox(width: 8),
            Text("Social proof",
                style: TextStyle(
                    color: text, fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(link,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: text, fontSize: 13)),
              ),
              IconButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: link));
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Link copied to clipboard")),
                  );
                },
                icon: Icon(Icons.copy_rounded, color: primary),
              ),
              IconButton(
                onPressed: () async {
                  if (uri != null) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    _toast("Invalid link");
                  }
                },
                icon: Icon(Icons.open_in_new_rounded, color: primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _personalDetailsCard(Color text, Color sub, Color primary) {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.badge_rounded, color: primary),
            const SizedBox(width: 8),
            Text("Personal Information",
                style: TextStyle(
                    color: text, fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          const SizedBox(height: 12),
          _infoRow(Icons.person, "Name", widget.name, sub, text),
          _infoRow(Icons.bloodtype, "Blood Group", widget.bloodGroup, sub, text),
          if (widget.gender != null)
            _infoRow(Icons.wc_rounded, "Gender", widget.gender!, sub, text),
          if (widget.age != null)
            _infoRow(Icons.cake_rounded, "Age", "${widget.age}", sub, text),
          _infoRow(Icons.local_hospital, "Hospital", widget.hospital, sub, text),
          if (widget.address?.trim().isNotEmpty ?? false)
            _infoRow(Icons.place_rounded, "Address", widget.address!, sub, text),
          _infoRow(Icons.phone, "Contact", widget.phone, sub, text),
        ],
      ),
    );
  }
Widget _lazyMapSection(Color primary) {
  return VisibilityDetector(
    key: const Key('map-section'),
    onVisibilityChanged: (info) {
      if (info.visibleFraction > 0.25 && !_mapVisible) {
        setState(() => _mapVisible = true);
      }
    },
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: !_mapVisible
          ? Container(
              height: 280,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: primary.withOpacity(0.05)),
              child: const Center(child: CircularProgressIndicator()))
          : Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 280,
                    child: GoogleMap(
                      mapType: MapType.normal,
                      initialCameraPosition: CameraPosition(
                        target: LatLng(widget.latitude, widget.longitude),
                        zoom: 14,
                      ),
                      markers: {
                        Marker(
                          markerId: const MarkerId('loc'),
                          position: LatLng(widget.latitude, widget.longitude),
                          infoWindow: InfoWindow(
                              title: widget.hospital, snippet: widget.name),
                        ),
                      },
                      zoomControlsEnabled: false, // we’ll make custom buttons
                      myLocationButtonEnabled: true,
                      fortyFiveDegreeImageryEnabled: true,
                      onMapCreated: (controller) {
                        _mapController = controller;
                      },
                      gestureRecognizers: {
                        Factory<OneSequenceGestureRecognizer>(
                            () => EagerGestureRecognizer())
                      },
                    ),
                  ),
                ),

                // Custom controls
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

Widget _mapButton(IconData icon, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: Icon(icon, color: Colors.black87, size: 20),
    ),
  );
}

  Widget _contactOptions(Color text, Color primary) {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.contact_phone_rounded, color: primary),
            const SizedBox(width: 8),
            Text("Ways to Contact",
                style: TextStyle(
                    color: text, fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: ElevatedButton.icon(
                      onPressed: _callNeedy,
                      icon: const Icon(Icons.call),
                      label: const Text("Call"),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green))),
              const SizedBox(width: 10),
              Expanded(
                  child: ElevatedButton.icon(
                      onPressed: _smsNeedy,
                      icon: const Icon(Icons.sms),
                      label: const Text("SMS"),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent))),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: widget.needyUserId == null ? null : _startInAppChat,
            icon: const Icon(Icons.chat_bubble_rounded),
            label: const Text("In-app Chat"),
            style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                minimumSize: const Size.fromHeight(46)),
          ),
        ],
      ),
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
        color: (isDark ? Colors.black : Colors.white).withOpacity(0.65),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: primary.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _infoRow(
          IconData icon, String label, String value, Color sub, Color valueColor) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, size: 18, color: sub),
          const SizedBox(width: 10),
          Text("$label: ",
              style: TextStyle(color: sub, fontWeight: FontWeight.w600)),
          Expanded(
              child: Text(value,
                  style: TextStyle(
                      color: valueColor, fontWeight: FontWeight.w500))),
        ]),
      );

  // ---------- Logic ----------
  Future<void> _callNeedy() async =>
      await launchUrl(Uri(scheme: 'tel', path: widget.phone));

  Future<void> _smsNeedy() async =>
      await launchUrl(Uri(scheme: 'sms', path: widget.phone));

  Future<void> _startInAppChat() async {
    try {
      final me = StreamService.client.state.currentUser;
      if (me == null) return _toast("Chat user not connected");
      final otherId = widget.needyUserId!;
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

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Color _getUrgencyColor(String urgency, Color base) {
    switch (urgency.toLowerCase()) {
      case 'critical':
        return Colors.redAccent;
      case 'high':
        return Colors.orangeAccent;
      default:
        return base;
    }
  }
}

// Optimized, visible glowing animated background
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

    // Main fill
    final bgPaint = Paint()..color = background;
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Moving gradient
    final gradient = RadialGradient(
      center: Alignment(offset.dx / size.width * 2 - 1,
          offset.dy / size.height * 2 - 1),
      radius: 1.0,
      colors: [bleed, background],
    );
    final rect = Offset.zero & size;
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    // Subtle secondary glow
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
