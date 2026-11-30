import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../models/booth_frame.dart';
import '../models/booth_layout.dart';
import '../models/photo_filter.dart';

class Shot {
  final Uint8List bytes;
  final bool mirror; // true kalau kamera depan
  Shot(this.bytes, {required this.mirror});
}

class BoothState extends ChangeNotifier {
  /// Pilihan timer dalam detik. 0 = tanpa timer.
  static const timerOptions = [3, 5, 10, 0];

  BoothFrame frame = BoothFrame.all.first;
  PhotoFilter filter = PhotoFilter.all.first;
  BoothLayout layout = BoothLayout.strip;
  String caption = 'Sweet Memories';
  int shotCount = 4;
  int timerSeconds = 3;
  final List<Shot> shots = [];

  void selectFrame(BoothFrame f) { frame = f; notifyListeners(); }
  void selectFilter(PhotoFilter f) { filter = f; notifyListeners(); }

  void selectLayout(BoothLayout l) {
    layout = l;
    if (!l.counts.contains(shotCount)) shotCount = l.counts.last;
    notifyListeners();
  }

  void setCaption(String s) { caption = s; }
  void setShotCount(int n) { shotCount = n; notifyListeners(); }
  void setTimer(int s) { timerSeconds = s; notifyListeners(); }

  /// Ganti ke pilihan timer berikutnya (3 → 5 → 10 → tanpa → 3 ...).
  void cycleTimer() {
    final i = timerOptions.indexOf(timerSeconds);
    setTimer(timerOptions[(i + 1) % timerOptions.length]);
  }

  void addShot(Shot s) { shots.add(s); notifyListeners(); }
  void clearShots() { shots.clear(); notifyListeners(); }
}

/// Satu instance dipakai semua layar.
final booth = BoothState();