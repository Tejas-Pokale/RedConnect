import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/controllers/theme-controller.dart';

class ProfileAvatarWidget extends StatefulWidget {
  final String imageUrl;
  final double radius;
  final VoidCallback? onEditTap;
  final VoidCallback? onImageTap;
  final bool showEditButton;

  const ProfileAvatarWidget({
    super.key,
    required this.imageUrl,
    required this.radius,
    this.onEditTap,
    this.onImageTap,
    this.showEditButton = true,
  });

  @override
  State<ProfileAvatarWidget> createState() => _ProfileAvatarWidgetState();
}

class _ProfileAvatarWidgetState extends State<ProfileAvatarWidget>
    with AutomaticKeepAliveClientMixin {
  late String _cachedUrl;

  @override
  void initState() {
    super.initState();
    _cachedUrl = widget.imageUrl;
  }

  @override
  void didUpdateWidget(ProfileAvatarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update only when URL changes
    if (widget.imageUrl != oldWidget.imageUrl) {
      setState(() => _cachedUrl = widget.imageUrl);
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;

    return GestureDetector(
      onTap: widget.onImageTap,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          // Avatar with caching and no flicker
          CircleAvatar(
            radius: widget.radius,
            backgroundColor: primary.withOpacity(0.15),
            child: ClipOval(
              child: _cachedUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: _cachedUrl,
                      width: widget.radius * 2,
                      height: widget.radius * 2,
                      fit: BoxFit.cover,
                      fadeInDuration: Duration.zero,
                      fadeOutDuration: Duration.zero,
                      placeholder: (context, url) => const SizedBox(),
                      errorWidget: (context, url, error) => Icon(
                        Icons.person,
                        color: primary,
                        size: widget.radius,
                      ),
                    )
                  : Icon(Icons.person, color: primary, size: widget.radius),
            ),
          ),

          // Edit button
          if (widget.showEditButton)
            Positioned(
              bottom: 0,
              right: 2,
              child: GestureDetector(
                onTap: widget.onEditTap,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add_a_photo_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
