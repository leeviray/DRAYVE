import 'dart:async' show unawaited;
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:drayve/providers/auth_provider.dart';
import 'package:drayve/widgets/user_avatar.dart';

class DiscussionTab
    extends
        StatefulWidget {
  final String driverName;
  final bool isMobile;

  const DiscussionTab({super.key, required this.driverName, required this.isMobile});

  @override
  State<
    DiscussionTab
  >
  createState() => _DiscussionTabState();
}

class _DiscussionTabState
    extends
        State<
          DiscussionTab
        > {
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _messagesStream;

  // Cache hasil decode base64 dan profil user lain agar tidak kedip saat rebuild/mengetik.
  final Map<String, Uint8List> _decodedCache = {};
  final Map<String, ({String? name, Uint8List? bytes, String? url})> _userProfileCache = {};
  final Set<String> _fetchingUids = {};

  @override
  void initState() {
    super.initState();
    _messagesStream = _createMessagesStream(widget.driverName);
  }

  @override
  void didUpdateWidget(covariant DiscussionTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.driverName != widget.driverName) {
      _messagesStream = _createMessagesStream(widget.driverName);
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _createMessagesStream(
    String driverName,
  ) {
    return FirebaseFirestore.instance
        .collection('driver_discussions')
        .doc(driverName)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Uint8List? _decodeCached(String? base64Str) {
    if (base64Str == null || base64Str.isEmpty) return null;
    final cached = _decodedCache[base64Str];
    if (cached != null) return cached;
    try {
      final bytes = base64Decode(base64Str);
      _decodedCache[base64Str] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  void _ensureUserAvatarLoaded(String uid) {
    if (uid.isEmpty ||
        _userProfileCache.containsKey(uid) ||
        _fetchingUids.contains(uid)) {
      return;
    }
    _fetchingUids.add(uid);
    FirebaseFirestore.instance.collection('users').doc(uid).get().then(
      (doc) {
        if (!mounted) return;
        if (doc.exists) {
          final data = doc.data();
          final name = data?['name'] as String?;
          final b64 = data?['photoBase64'] as String?;
          final url = data?['photoURL'] as String?;
          setState(() {
            _userProfileCache[uid] = (
              name: name,
              bytes: _decodeCached(b64),
              url: url,
            );
          });
        } else {
          _userProfileCache[uid] = (name: null, bytes: null, url: null);
        }
      },
    ).catchError((_) {
      _userProfileCache[uid] = (name: null, bytes: null, url: null);
    });
  }

  Future<void> _notifyComment({
    required String driverName,
    required String userName,
    required String comment,
  }) async {
    try {
      await Dio().post(
        'https://drayve-notif-api.vercel.app/api/notify',
        data: {
          'driverName': driverName,
          'userName': userName,
          'comment': comment,
        },
      );
    } catch (e) {
      debugPrint('Notify API error: $e');
    }
  }

  Future<
    void
  >
  _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser ==
        null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'You must be logged in to join the discussion!',
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: const Color(
            0xFFE8002D,
          ),
        ),
      );
      return;
    }

    setState(
      () => _isSending = true,
    );

    final authProvider = context.read<AuthProvider>();
    final userName = authProvider.displayName;
    final senderPhotoUrl = authProvider.photoUrl ?? '';
    final senderPhotoBase64 = authProvider.photoBase64 ?? '';

    try {
      await FirebaseFirestore.instance
          .collection(
            'driver_discussions',
          )
          .doc(
            widget.driverName,
          )
          .collection(
            'messages',
          )
          .add({
            'uid': currentUser.uid,
            'userName': userName,
            'photoURL': senderPhotoUrl,
            if (senderPhotoBase64.isNotEmpty) 'photoBase64': senderPhotoBase64,
            'text': text,
            'timestamp': FieldValue.serverTimestamp(),
          });

      _messageController.clear();
      unawaited(
        _notifyComment(
          driverName: widget.driverName,
          userName: userName,
          comment: text,
        ),
      );
    } catch (
      e
    ) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to send message.',
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted)
        setState(
          () => _isSending = false,
        );
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final paddingH = widget.isMobile
        ? 24.0
        : 80.0;
    final currentUser = FirebaseAuth.instance.currentUser;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: paddingH,
        vertical: widget.isMobile ? 24.0 : 40.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "FAN DISCUSSION",
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: widget.isMobile
                  ? 32
                  : 48,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            "Share your thoughts about ${widget.driverName}",
            style: GoogleFonts.montserrat(
              color: Colors.white54,
              fontSize: 16,
            ),
          ),
          SizedBox(
            height: widget.isMobile ? 16 : 32,
          ),

          Container(
            height: widget.isMobile ? 330 : 400,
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
              children: [
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _messagesStream,
                    builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return Center(
                                  child: Text(
                                    'Error loading discussions.',
                                    style: GoogleFonts.montserrat(
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                );
                              }
                              if (snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  !snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(
                                      0xFFE10600,
                                    ),
                                  ),
                                );
                              }

                              final docs =
                                  snapshot.data?.docs ??
                                  [];

                              if (docs.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No discussions yet. Be the first to comment!',
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white54,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                );
                              }

                              final authProvider = context.watch<AuthProvider>();

                              return ListView.builder(
                                reverse: true,
                                padding: const EdgeInsets.all(
                                  24,
                                ),
                                itemCount: docs.length,
                                itemBuilder:
                                    (
                                      context,
                                      index,
                                    ) {
                                      final data = docs[index].data();
                                      final msgUid = (data['uid'] as String?) ?? '';
                                      final isMe =
                                          currentUser !=
                                              null &&
                                          msgUid ==
                                              currentUser.uid;

                                      String resolvedName;
                                      Uint8List? avatarBytes;
                                      String? avatarUrl;
                                      if (isMe) {
                                        // Selalu sinkron dengan nama & foto terbaru user saat ini.
                                        resolvedName = authProvider.displayName;
                                        avatarBytes = authProvider.photoBytes;
                                        avatarUrl = authProvider.photoUrl;
                                      } else {
                                        _ensureUserAvatarLoaded(msgUid);
                                        final liveProfile = _userProfileCache[msgUid];
                                        resolvedName = (liveProfile?.name != null &&
                                                liveProfile!.name!.isNotEmpty)
                                            ? liveProfile.name!
                                            : ((data['userName'] as String?) ?? 'Anonymous');
                                        avatarBytes = liveProfile?.bytes ??
                                            _decodeCached(data['photoBase64'] as String?);
                                        avatarUrl = (liveProfile?.url != null &&
                                                liveProfile!.url!.isNotEmpty)
                                            ? liveProfile.url
                                            : data['photoURL'] as String?;
                                      }

                                      final timestamp = data['timestamp'] as Timestamp?;
                                      String timeAgoText = '';
                                      if (timestamp != null) {
                                        final dateTime = timestamp.toDate();
                                        timeAgoText = timeago.format(dateTime);
                                      }

                                      return _buildChatBubble(
                                        userName: resolvedName,
                                        text:
                                            data['text'] ??
                                            '',
                                        photoBytes: avatarBytes,
                                        photoUrl: avatarUrl,
                                        isMe: isMe,
                                        timeAgo: timeAgoText,
                                      );
                                    },
                              );
                            },
                      ),
                ),

                Container(
                  padding: const EdgeInsets.all(
                    16,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white12,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          onTapOutside: (_) =>
                              FocusManager.instance.primaryFocus?.unfocus(),
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                          ),
                          onSubmitted: (
                            _,
                          ) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText:
                                currentUser ==
                                    null
                                ? "Login to join the discussion..."
                                : "Type your message...",
                            hintStyle: GoogleFonts.montserrat(
                              color: Colors.white38,
                            ),
                            filled: true,
                            fillColor: Colors.black.withOpacity(
                              0.5,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                30,
                              ),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          enabled:
                              currentUser !=
                              null,
                        ),
                      ),
                      const SizedBox(
                        width: 12,
                      ),
                      GestureDetector(
                        onTap: _isSending
                            ? null
                            : _sendMessage,
                        child: Container(
                          padding: const EdgeInsets.all(
                            14,
                          ),
                          decoration: BoxDecoration(
                            color:
                                currentUser ==
                                    null
                                ? Colors.grey[800]
                                : const Color(
                                    0xFFE10600,
                                  ),
                            shape: BoxShape.circle,
                          ),
                          child: _isSending
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 80,
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble({
    required String userName,
    required String text,
    Uint8List? photoBytes,
    String? photoUrl,
    required bool isMe,
    required String timeAgo,
  }) {
    final Widget avatar = UserAvatar(
      photoBytes: photoBytes,
      photoUrl: photoUrl,
      size: 40,
      fallbackText: userName,
      backgroundColor: isMe
          ? const Color(0xFFE10600).withValues(alpha: 0.5)
          : Colors.white12,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            avatar,
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    if (isMe && timeAgo.isNotEmpty) ...[
                      Text(
                        timeAgo,
                        style: GoogleFonts.montserrat(
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      isMe ? "You" : userName,
                      style: GoogleFonts.montserrat(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (!isMe && timeAgo.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        timeAgo,
                        style: GoogleFonts.montserrat(
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isMe
                        ? const Color(0xFFE10600)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isMe ? 16 : 0),
                      bottomRight: Radius.circular(isMe ? 0 : 16),
                    ),
                  ),
                  child: Text(
                    text,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 12),
            avatar,
          ],
        ],
      ),
    );
  }
}
