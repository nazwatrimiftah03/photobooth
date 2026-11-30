import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/placed_sticker.dart';

class StickerBaker {
  static Future<Uint8List> bake(
      Uint8List base, List<PlacedSticker> stickers) async {
    if (stickers.isEmpty) return base;

    final codec = await ui.instantiateImageCodec(base);
    final img = (await codec.getNextFrame()).image;
    final w = img.width.toDouble(), h = img.height.toDouble();

    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder, Rect.fromLTWH(0, 0, w, h));
    c.drawImage(img, Offset.zero, Paint());

    for (final s in stickers) {
      final tp = TextPainter(
        text: TextSpan(
          text: s.emoji,
          style: TextStyle(fontSize: PlacedSticker.baseFraction * w * s.scale),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      c.save();
      c.translate(s.dx * w, s.dy * h);
      c.rotate(s.angle);
      tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
      c.restore();
    }

    final out = await recorder.endRecording().toImage(img.width, img.height);
    final data = await out.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
}