import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'constants.dart';

/// Padanan rememberImageModel (§3.8) — resolver urut:/// 1. imageUrl kosong            -> asset fallback (product_converse)
/// 2. `http://` / `https://`     -> CachedNetworkImage (error -> fallback)
/// 3. selain itu (nama drawable) -> assets/images/\<nama\>.jpg
ImageProvider<Object> resolveImageProvider(String imageUrl) {
  final fallback = const AssetImage(
    'assets/images/$fallbackImageAsset.jpg',
  );

  final trimmed = imageUrl.trim();
  if (trimmed.isEmpty) return fallback;

  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return CachedNetworkImageProvider(trimmed);
  }

  return AssetImage('assets/images/$trimmed.jpg');
}

/// Widget gambar produk dengan fallback asset saat URL network gagal.
/// Fallback asset itu sendiri aman (selalu ada di assets).
Widget productImage(String imageUrl, {BoxFit fit = BoxFit.cover}) {
  final trimmed = imageUrl.trim();
  final isNetwork =
      trimmed.startsWith('http://') || trimmed.startsWith('https://');

  if (!isNetwork) {
    return Image(
      image: resolveImageProvider(trimmed),
      fit: fit,
    );
  }

  return CachedNetworkImage(
    imageUrl: trimmed,
    fit: fit,
    errorWidget: (_, _, _) => Image(
      image: resolveImageProvider(''),
      fit: fit,
    ),
  );
}
