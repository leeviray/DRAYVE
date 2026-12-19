import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:drayve/widgets/drayve_network_image.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:drayve/data/data_sosmed.dart';
import 'package:drayve/data/f1_photos.dart';
import 'package:drayve/pages/login_signup_page.dart';
import 'package:drayve/providers/auth_provider.dart';
import 'package:drayve/providers/favorite_provider.dart';
import 'package:drayve/pages/photo_viewer_page.dart';

class LatestPostTab
    extends
        StatelessWidget {
  final String driverName;
  final String driverTeam;
  final String fotoAset;
  final bool isMobile;
  final VoidCallback? onOpenDiscussion;

  const LatestPostTab({
    super.key,
    required this.driverName,
    required this.driverTeam,
    required this.fotoAset,
    required this.isMobile,
    this.onOpenDiscussion,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    DriverSocialData? socialData;
    try {
      socialData = dataSosmedF1.firstWhere(
        (
          data,
        ) =>
            data.driverName.toLowerCase() ==
            driverName.toLowerCase(),
      );
    } catch (
      e
    ) {
      socialData = null;
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile
            ? 24.0
            : 80.0,
        vertical: 40.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "LATEST UPDATES",
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: isMobile
                  ? 32
                  : 48,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(
            height: 48,
          ),

          if (socialData ==
                  null ||
              socialData.posts.isEmpty)
            Text(
              "No recent updates from $driverName.",
              style: GoogleFonts.montserrat(
                color: Colors.white54,
              ),
            )
          else
            ...socialData.posts.asMap().entries.map(
              (
                entry,
              ) => InteractivePostCard(
                post: entry.value,
                postIndex: entry.key,
                driverName: driverName,
                driverTeam: driverTeam,
                fotoAset: fotoAset,
                onOpenDiscussion: onOpenDiscussion,
              ),
            ),
        ],
      ),
    );
  }
}

class InteractivePostCard
    extends
        StatefulWidget {
  final PostData post;
  final int postIndex;
  final String driverName;
  final String driverTeam;
  final String fotoAset;
  final VoidCallback? onOpenDiscussion;

  const InteractivePostCard({
    super.key,
    required this.post,
    this.postIndex = 0,
    required this.driverName,
    required this.driverTeam,
    required this.fotoAset,
    this.onOpenDiscussion,
  });

  @override
  State<
    InteractivePostCard
  >
  createState() => _InteractivePostCardState();
}

class _InteractivePostCardState
    extends
        State<
          InteractivePostCard
        > {
  String get _postKey => '${widget.driverName}_${widget.postIndex}';

  void _openPhoto(ImageProvider provider, String tag) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhotoViewerPage(
          imageProvider: provider,
          heroTag: tag,
          title: widget.driverName,
        ),
      ),
    );
  }

  Future<void> _handleLike() async {
    final favoriteProvider = context.read<FavoriteProvider>();
    if (!context.read<AuthProvider>().isLoggedIn) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AuthPage()),
      );
      if (result == true && mounted) {
        await favoriteProvider.togglePostLike(_postKey, forceLike: true);
      }
    } else {
      await favoriteProvider.togglePostLike(_postKey);
    }
  }

  void _handleComment() {
    widget.onOpenDiscussion?.call();
  }

  Future<void> _handleShare() async {
    final shareText =
        '${widget.driverName} (${widget.driverTeam}) on DRAYVE:\n'
        '"${widget.post.content}"\n\n'
        'https://drayve-l44p1.web.app';
    try {
      await Share.share(shareText, subject: '${widget.driverName} - DRAYVE');
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: shareText));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Post copied to clipboard!',
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: const Color(0xFFE8002D),
        ),
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final favoriteProvider = context.watch<FavoriteProvider>();
    final bool isLiked = favoriteProvider.isPostLiked(_postKey);
    final int currentLikes = widget.post.likes + (isLiked ? 1 : 0);

    return Container(
      margin: const EdgeInsets.only(
        bottom: 32,
      ),
      padding: const EdgeInsets.all(
        24,
      ),
      decoration: BoxDecoration(
        color:
            const Color(
              0xFF15151E,
            ).withOpacity(
              0.9,
            ),
        borderRadius: BorderRadius.circular(
          16,
        ),
        border: Border.all(
          color: Colors.white12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white12,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  widget.fotoAset,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  cacheWidth: kIsWeb ? null : 160,
                  errorBuilder:
                      (
                        context,
                        error,
                        stackTrace,
                      ) => const Icon(
                        Icons.person,
                        color: Colors.white54,
                      ),
                ),
              ),
              const SizedBox(
                width: 16,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.driverName,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      "${widget.post.timeAgo}  •  ${widget.driverTeam}",
                      style: GoogleFonts.montserrat(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.more_horiz,
                color: Colors.white54,
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            widget.post.content,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                final photoUrl = getDriverPostPhotoUrl(
                  widget.driverName,
                  widget.postIndex,
                );
                _openPhoto(
                  kIsWeb
                      ? NetworkImage(photoUrl) as ImageProvider
                      : CachedNetworkImageProvider(photoUrl),
                  "post-${widget.driverName}-${widget.postIndex}-${widget.post.content.hashCode}",
                );
              },
              child: Hero(
                tag:
                    "post-${widget.driverName}-${widget.postIndex}-${widget.post.content.hashCode}",
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    12,
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: DrayveNetworkImage(
                      imageUrl: getDriverPostPhotoUrl(
                        widget.driverName,
                        widget.postIndex,
                      ),
                      fit: BoxFit.cover,
                      placeholder: (_) => Container(color: Colors.white10),
                      errorWidget: (_) => Container(
                        color: Colors.white10,
                        child: Image.asset(
                          widget.fotoAset,
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.broken_image,
                            color: Colors.white54,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 6,
          ),
          Text(
            "Photo: Wikimedia Commons (CC BY-SA)",
            style: GoogleFonts.montserrat(
              color: Colors.white38,
              fontSize: 11,
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          const Divider(
            color: Colors.white12,
            height: 1,
          ),
          const SizedBox(
            height: 16,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _handleLike,
                  child: _buildActionBtn(
                    isLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    "${currentLikes ~/ 1000}k",
                    isLiked
                        ? const Color(
                            0xFFE8002D,
                          )
                        : Colors.white54,
                  ),
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _handleComment,
                  child: _buildActionBtn(
                    Icons.chat_bubble_outline,
                    "${widget.post.comments}",
                    Colors.white54,
                  ),
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _handleShare,
                  child: _buildActionBtn(
                    Icons.share,
                    "Share",
                    Colors.white54,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(
    IconData icon,
    String label,
    Color color,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: color,
          size: 20,
        ),
        const SizedBox(
          width: 8,
        ),
        Text(
          label,
          style: GoogleFonts.montserrat(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
