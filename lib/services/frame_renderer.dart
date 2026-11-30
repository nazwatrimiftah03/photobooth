import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/booth_frame.dart';
import '../models/booth_layout.dart';
import '../state/booth_state.dart';

class _Slot {
  final Rect rect;
  final double angle;
  _Slot(this.rect, this.angle);
}

class FrameRenderer {
  static const double w = 800, pad = 56, gap = 44, photoH = 520, footer = 230;

  static Future<Uint8List> compose(
      List<Shot> shots, BoothFrame frame, String caption) async {
    final layout = booth.layout;
    final (slots, h) = _plan(layout, shots.length, frame);
    final size = Size(w, h);
    final seed = BoothFrame.all.indexOf(frame) * 31 + 7;

    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder, Offset.zero & size);

    drawBackground(c, size, frame);
    _scatter(c, size, frame, seed);

    for (var i = 0; i < shots.length; i++) {
      await _drawPhoto(c, shots[i], slots[i], frame, i, seed, layout);
    }
    _drawFooter(c, frame, caption, h);

    final img = await recorder.endRecording().toImage(w.toInt(), h.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  // ---------- Denah posisi foto untuk tiap layout ----------
  static (List<_Slot>, double) _plan(BoothLayout layout, int n, BoothFrame f) {
    final slots = <_Slot>[];
    double bottom = 0;

    switch (layout) {
      case BoothLayout.strip:
        const photoW = w - pad * 2;
        var y = pad;
        for (var i = 0; i < n; i++) {
          final angle = f.tilt ? (i.isEven ? -0.018 : 0.018) : 0.0;
          slots.add(_Slot(Rect.fromLTWH(pad, y, photoW, photoH), angle));
          y += photoH + gap;
        }
        bottom = y - gap;

      case BoothLayout.grid:
        final cw = (w - pad * 2 - gap) / 2;
        final ch = cw * 3 / 4; // 4:3 sama dengan viewfinder
        final rows = (n / 2).ceil();
        for (var i = 0; i < n; i++) {
          final col = i % 2, row = i ~/ 2;
          final angle = f.tilt ? (i.isEven ? -0.02 : 0.02) : 0.0;
          slots.add(_Slot(
              Rect.fromLTWH(pad + col * (cw + gap), pad + row * (ch + gap),
                  cw, ch),
              angle));
        }
        bottom = pad + rows * ch + (rows - 1) * gap;

      case BoothLayout.collage:
        const cw = 380.0, ch = 285.0, step = 225.0;
        for (var i = 0; i < n; i++) {
          final x = i.isEven ? pad : w - pad - cw;
          final angle = i.isEven ? -0.06 : 0.06;
          slots.add(_Slot(Rect.fromLTWH(x, pad + i * step, cw, ch), angle));
        }
        bottom = pad + (n - 1) * step + ch;
    }
    return (slots, bottom + footer);
  }

  // ---------- Background & pola (dipakai juga untuk preview kartu) ----------
  static void drawBackground(Canvas c, Size s, BoothFrame f,
      {double scale = 1}) {
    c.drawRect(Offset.zero & s, Paint()..color = f.bg);
    final p = Paint()
      ..color = f.pc.withValues(alpha: 0.35)
      ..isAntiAlias = true;

    switch (f.pattern) {
      case FramePattern.none:
        break;

      case FramePattern.dots:
        final step = 44 * scale, r = 6 * scale;
        var row = 0;
        for (var y = step / 2; y < s.height + step; y += step, row++) {
          for (var x = row.isOdd ? 0.0 : step / 2; x < s.width + step; x += step) {
            c.drawCircle(Offset(x, y), r, p);
          }
        }

      case FramePattern.stripes:
        final step = 36 * scale;
        for (var x = -s.height; x < s.width; x += step * 2) {
          final path = Path()
            ..moveTo(x, 0)
            ..lineTo(x + step, 0)
            ..lineTo(x + step + s.height, s.height)
            ..lineTo(x + s.height, s.height)
            ..close();
          c.drawPath(path, p);
        }

      case FramePattern.checker:
        final step = 50 * scale;
        final rows = (s.height / step).ceil(), cols = (s.width / step).ceil();
        for (var ri = 0; ri < rows; ri++) {
          for (var ci = 0; ci < cols; ci++) {
            if ((ri + ci).isEven) {
              c.drawRect(Rect.fromLTWH(ci * step, ri * step, step, step), p);
            }
          }
        }

      case FramePattern.gingham:
        final step = 46 * scale;
        final band = Paint()..color = f.pc.withValues(alpha: 0.18);
        for (var i = 0; i * step < s.height; i += 2) {
          c.drawRect(Rect.fromLTWH(0, i * step, s.width, step), band);
        }
        for (var i = 0; i * step < s.width; i += 2) {
          c.drawRect(Rect.fromLTWH(i * step, 0, step, s.height), band);
        }

      case FramePattern.grid:
        final step = 44 * scale;
        final line = Paint()
          ..color = f.pc.withValues(alpha: 0.25)
          ..strokeWidth = 2 * scale;
        for (var x = 0.0; x < s.width; x += step) {
          c.drawLine(Offset(x, 0), Offset(x, s.height), line);
        }
        for (var y = 0.0; y < s.height; y += step) {
          c.drawLine(Offset(0, y), Offset(s.width, y), line);
        }

      case FramePattern.glyph:
        final tp = TextPainter(
          text: TextSpan(
              text: f.glyph,
              style: TextStyle(
                  fontSize: 34 * scale,
                  color: f.pc.withValues(alpha: 0.4))),
          textDirection: TextDirection.ltr,
        )..layout();
        final step = 72 * scale;
        var row = 0;
        for (var y = 0.0; y < s.height + step; y += step, row++) {
          for (var x = row.isOdd ? 0.0 : step / 2; x < s.width + step; x += step) {
            tp.paint(c, Offset(x - tp.width / 2, y - tp.height / 2));
          }
        }
    }
  }

  // Emoji kecil transparan yang bertebaran di background
  static void _scatter(Canvas c, Size s, BoothFrame f, int seed) {
    if (f.stickers.isEmpty) return;
    final rnd = Random(seed);
    c.saveLayer(null, Paint()..color = Colors.white.withValues(alpha: 0.4));
    for (var i = 0; i < 24; i++) {
      _emoji(c, f.stickers[i % f.stickers.length],
          Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height),
          26 + rnd.nextDouble() * 16,
          angle: (rnd.nextDouble() - 0.5) * 0.8);
    }
    c.restore();
  }

  // ---------- Satu foto + bingkai + stiker ----------
  static Future<void> _drawPhoto(Canvas c, Shot shot, _Slot slot, BoothFrame f,
      int i, int seed, BoothLayout layout) async {
    final dst = slot.rect;
    final big = layout == BoothLayout.strip;
    final photoRadius = big ? 26.0 : 18.0;
    final matPad = big ? 12.0 : 10.0;
    final stickerSize = switch (layout) {
      BoothLayout.strip => 66.0,
      BoothLayout.collage => 56.0,
      BoothLayout.grid => 44.0,
    };
    final stickerCount = layout == BoothLayout.grid ? 1 : 2;

    final codec = await ui.instantiateImageCodec(shot.bytes);
    final img = (await codec.getNextFrame()).image;

    final target = dst.width / dst.height;
    final srcRatio = img.width / img.height;
    Rect src;
    if (srcRatio > target) {
      final nw = img.height * target;
      src = Rect.fromLTWH((img.width - nw) / 2, 0, nw, img.height.toDouble());
    } else {
      final nh = img.width / target;
      src = Rect.fromLTWH(0, (img.height - nh) / 2, img.width.toDouble(), nh);
    }

    c.save();
    if (slot.angle != 0) {
      c.translate(dst.center.dx, dst.center.dy);
      c.rotate(slot.angle);
      c.translate(-dst.center.dx, -dst.center.dy);
    }

    // bayangan
    final matRect = dst.inflate(matPad);
    final matR =
    RRect.fromRectAndRadius(matRect, Radius.circular(photoRadius + 10));
    c.drawRRect(
      matR.shift(const Offset(0, 8)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // bingkai (mat) sesuai gaya border
    final matPaint = Paint()..color = f.mat;
    if (f.border == FrameBorder.scallop) {
      const r = 12.0, step = 24.0;
      for (var x = matRect.left + 12; x < matRect.right - 6; x += step) {
        c.drawCircle(Offset(x, matRect.top), r, matPaint);
        c.drawCircle(Offset(x, matRect.bottom), r, matPaint);
      }
      for (var y = matRect.top + 12; y < matRect.bottom - 6; y += step) {
        c.drawCircle(Offset(matRect.left, y), r, matPaint);
        c.drawCircle(Offset(matRect.right, y), r, matPaint);
      }
    }
    c.drawRRect(matR, matPaint);

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = f.accent
      ..strokeWidth = 3
      ..isAntiAlias = true;
    switch (f.border) {
      case FrameBorder.dashed:
        _dashedRRect(c, matR.deflate(6), line);
      case FrameBorder.double:
        c.drawRRect(matR.deflate(5), line);
      case FrameBorder.solid:
      case FrameBorder.scallop:
        break;
    }

    // foto (dengan filter warna yang dipilih)
    final photoR = RRect.fromRectAndRadius(dst, Radius.circular(photoRadius));
    c.save();
    c.clipRRect(photoR);
    if (shot.mirror) {
      c.translate(dst.center.dx, 0);
      c.scale(-1, 1);
      c.translate(-dst.center.dx, 0);
    }
    c.drawImageRect(
      img,
      src,
      dst,
      Paint()
        ..filterQuality = FilterQuality.high
        ..isAntiAlias = true
        ..colorFilter = booth.filter.colorFilter,
    );
    c.restore();

    c.drawRRect(
      photoR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = f.border == FrameBorder.solid ? 2 : 6
        ..color = f.accent,
    );

    // stiker di sudut acak
    if (f.stickers.isNotEmpty) {
      final rnd = Random(seed + i * 13);
      final corners = [dst.topLeft, dst.topRight, dst.bottomLeft, dst.bottomRight]
        ..shuffle(rnd);
      for (var k = 0; k < stickerCount; k++) {
        _emoji(c, f.stickers[(i * 2 + k) % f.stickers.length], corners[k],
            stickerSize,
            angle: (rnd.nextDouble() - 0.5) * 0.7);
      }
    }
    c.restore();
  }

  // ---------- Footer ----------
  static void _drawFooter(Canvas c, BoothFrame f, String caption, double h) {
    final top = h - footer;
    _text(c, '${f.emoji} $caption ${f.emoji}', top + 34, 56, f.text, bold: true);
    _text(c, _today(), top + 118, 30, f.text.withValues(alpha: 0.7));

    if (f.stickers.isNotEmpty) {
      const step = 90.0;
      final n = f.stickers.length;
      final startX = w / 2 - (n - 1) * step / 2;
      for (var k = 0; k < n; k++) {
        _emoji(c, f.stickers[k], Offset(startX + k * step, top + 185), 46,
            angle: k.isEven ? -0.15 : 0.15);
      }
    }
  }

  // ---------- Helper ----------
  static void _emoji(Canvas c, String s, Offset center, double size,
      {double angle = 0}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(angle);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
  }

  static void _text(Canvas c, String text, double top, double size, Color color,
      {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
            color: color,
            fontSize: size,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: w - pad * 2);
    tp.paint(c, Offset((w - tp.width) / 2, top));
  }

  static void _dashedRRect(Canvas c, RRect r, Paint p,
      {double dash = 16, double space = 10}) {
    final path = Path()..addRRect(r);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        c.drawPath(m.extractPath(d, d + dash), p);
        d += dash + space;
      }
    }
  }

  static String _today() {
    const bln = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
      'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    final d = DateTime.now();
    return '${d.day} ${bln[d.month - 1]} ${d.year}';
  }
}