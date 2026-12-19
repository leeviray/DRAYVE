import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Avatar pengguna yang bebas kedip (flicker-free) saat keyboard muncul atau mengetik.
///
/// Prioritas tampilan:
/// 1. [photoBytes] (hasil decode sekali & di-cache oleh provider, menggunakan `gaplessPlayback: true`).
/// 2. [photoUrl] (foto akun Google / Gmail).
/// 3. [fallbackText] atau ikon default [Icons.person].
class UserAvatar extends StatelessWidget {
  final Uint8List? photoBytes;
  final String? photoUrl;
  final double size;
  final String? fallbackText;
  final Color backgroundColor;
  final double iconSize;

  const UserAvatar({
    super.key,
    this.photoBytes,
    this.photoUrl,
    this.size = 40,
    this.fallbackText,
    this.backgroundColor = const Color(0xFF2A2D34),
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (photoBytes != null && photoBytes!.isNotEmpty) {
      content = Image.memory(
        photoBytes!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    } else if (photoUrl != null && photoUrl!.isNotEmpty) {
      if (kIsWeb) {
        content = Image.network(
          photoUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => _buildFallback(),
        );
      } else {
        final memSize = (size * 2).round().clamp(64, 320);
        content = CachedNetworkImage(
          imageUrl: photoUrl!,
          width: size,
          height: size,
          memCacheWidth: memSize,
          fit: BoxFit.cover,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          placeholder: (_, _) => _buildFallback(),
          errorWidget: (_, _, _) => _buildFallback(),
        );
      }
    } else {
      content = _buildFallback();
    }

    return RepaintBoundary(
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: content,
        ),
      ),
    );
  }

  Widget _buildFallback() {
    final text = fallbackText?.trim();
    return Container(
      width: size,
      height: size,
      color: backgroundColor,
      alignment: Alignment.center,
      child: text != null && text.isNotEmpty
          ? Text(
              text[0].toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: size * 0.42,
              ),
            )
          : Icon(
              Icons.person,
              color: Colors.white70,
              size: iconSize,
            ),
    );
  }
}
