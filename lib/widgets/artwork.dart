import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Image provider for a thumbnail URL. `file://` URLs (local previews and
/// screenshot tests) load from disk; everything else goes through the cache.
ImageProvider artworkProvider(String url) => url.startsWith('file://')
    ? FileImage(File(Uri.parse(url).toFilePath()))
    : CachedNetworkImageProvider(url);

/// A video thumbnail with a quiet fallback. Every place that shows artwork
/// goes through here so placeholders and errors look the same everywhere.
class Artwork extends StatelessWidget {
  const Artwork({
    super.key,
    required this.url,
    this.radius = 8,
    this.fit = BoxFit.cover,
    this.iconSize = 22,
  });

  final String? url;
  final double radius;
  final BoxFit fit;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppColors.slate,
      alignment: Alignment.center,
      child: Icon(Icons.graphic_eq_rounded,
          color: AppColors.smoke, size: iconSize),
    );
    final u = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: u == null || u.isEmpty
          ? fallback
          : u.startsWith('file://')
          ? Image(
              image: artworkProvider(u),
              fit: fit,
              errorBuilder: (_, __, ___) => fallback,
            )
          : CachedNetworkImage(
              imageUrl: u,
              fit: fit,
              fadeInDuration: const Duration(milliseconds: 180),
              placeholder: (_, __) => Container(color: AppColors.graphite),
              errorWidget: (_, __, ___) => fallback,
            ),
    );
  }
}
