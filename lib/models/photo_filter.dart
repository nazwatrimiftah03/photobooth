import 'package:flutter/material.dart';

class PhotoFilter {
  final String label;
  final String emoji;
  final List<double>? matrix; // null = tanpa filter

  const PhotoFilter(this.label, this.emoji, this.matrix);

  /// Selalu mengembalikan filter valid (identitas kalau normal).
  ColorFilter get colorFilter => matrix == null
      ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
      : ColorFilter.matrix(matrix!);

  static const all = <PhotoFilter>[
    PhotoFilter('Normal', '✨', null),
    PhotoFilter('Pastel', '🍬', [
      0.7638, 0.2146, 0.0217, 0, 25,
      0.0638, 0.9146, 0.0217, 0, 25,
      0.0638, 0.2146, 0.7217, 0, 25,
      0, 0, 0, 1, 0,
    ]),
    PhotoFilter('Vivid', '🌈', [
      1.3937, -0.3576, -0.0361, 0, 0,
      -0.1063, 1.1424, -0.0361, 0, 0,
      -0.1063, -0.3576, 1.4639, 0, 0,
      0, 0, 0, 1, 0,
    ]),
    PhotoFilter('Warm', '🌅', [
      1.1, 0, 0, 0, 10,
      0, 1.0, 0, 0, 0,
      0, 0, 0.9, 0, -10,
      0, 0, 0, 1, 0,
    ]),
    PhotoFilter('Cool', '🧊', [
      0.92, 0, 0, 0, -8,
      0, 1.0, 0, 0, 0,
      0, 0, 1.1, 0, 12,
      0, 0, 0, 1, 0,
    ]),
    PhotoFilter('Rose', '🌸', [
      1.08, 0, 0.05, 0, 8,
      0, 0.95, 0.05, 0, 0,
      0.08, 0, 1.05, 0, 10,
      0, 0, 0, 1, 0,
    ]),
    PhotoFilter('Vintage', '📻', [
      0.393, 0.769, 0.189, 0, 0,
      0.349, 0.686, 0.168, 0, 0,
      0.272, 0.534, 0.131, 0, 0,
      0, 0, 0, 1, 0,
    ]),
    PhotoFilter('B&W', '🖤', [
      0.2126, 0.7152, 0.0722, 0, 0,
      0.2126, 0.7152, 0.0722, 0, 0,
      0.2126, 0.7152, 0.0722, 0, 0,
      0, 0, 0, 1, 0,
    ]),
    PhotoFilter('Noir', '🎬', [
      0.2764, 0.9298, 0.0939, 0, -38,
      0.2764, 0.9298, 0.0939, 0, -38,
      0.2764, 0.9298, 0.0939, 0, -38,
      0, 0, 0, 1, 0,
    ]),
    PhotoFilter('Fade', '☁️', [
      0.85, 0, 0, 0, 30,
      0, 0.85, 0, 0, 30,
      0, 0, 0.85, 0, 30,
      0, 0, 0, 1, 0,
    ]),
  ];
}