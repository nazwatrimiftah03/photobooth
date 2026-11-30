import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../models/photo_filter.dart';
import '../state/booth_state.dart';
import '../theme.dart';
import 'result_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _ctrl;
  List<CameraDescription> _cams = [];
  int _camIndex = 0;
  String? _error;
  bool _flash = false, _shooting = false, _fx = false;
  int _countdown = 0;

  bool get _isFront =>
      _cams.isNotEmpty &&
          _cams[_camIndex].lensDirection == CameraLensDirection.front;

  String get _timerLabel =>
      booth.timerSeconds == 0 ? 'Off' : '${booth.timerSeconds}s';

  /// Foto pertama pakai timer penuh, foto berikutnya maksimal 3 detik.
  int _delayFor(int shotIndex) {
    final t = booth.timerSeconds;
    if (shotIndex == 0) return t;
    if (t == 0) return 0;
    return t > 3 ? 3 : t;
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      _cams = await availableCameras();
      if (_cams.isEmpty) {
        setState(() => _error = 'Kamera tidak ditemukan di perangkat ini.');
        return;
      }
      final front =
      _cams.indexWhere((c) => c.lensDirection == CameraLensDirection.front);
      await _start(front >= 0 ? front : 0);
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.code.contains('AccessDenied')
          ? 'Izin kamera ditolak. Aktifkan lewat Pengaturan HP.'
          : 'Kamera error: ${e.description ?? e.code}');
    }
  }

  Future<void> _start(int index) async {
    final old = _ctrl;
    setState(() => _ctrl = null);
    await old?.dispose();

    final c = CameraController(_cams[index], ResolutionPreset.high,
        enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
    await c.initialize();
    try { await c.setFlashMode(FlashMode.off); } catch (_) {}
    if (!mounted) { await c.dispose(); return; }
    setState(() { _camIndex = index; _ctrl = c; _flash = false; });
  }

  void _flip() {
    if (_cams.length < 2 || _shooting) return;
    _start((_camIndex + 1) % _cams.length);
  }

  Future<void> _sequence() async {
    final ctrl = _ctrl;
    if (_shooting || ctrl == null) return;
    setState(() => _shooting = true);
    booth.clearShots();

    for (var i = 0; i < booth.shotCount; i++) {
      final delay = _delayFor(i);
      if (delay == 0) {
        // tanpa timer: jeda singkat supaya sempat siap
        await Future.delayed(const Duration(milliseconds: 500));
      } else {
        for (var n = delay; n >= 1; n--) {
          if (!mounted) return;
          setState(() => _countdown = n);
          await Future.delayed(const Duration(seconds: 1));
        }
      }
      if (!mounted) return;
      setState(() => _countdown = 0);

      try {
        await ctrl.setFlashMode(_flash ? FlashMode.always : FlashMode.off);
      } catch (_) {}
      try {
        final x = await ctrl.takePicture();
        booth.addShot(Shot(await x.readAsBytes(), mirror: _isFront));
      } catch (_) {}

      if (!mounted) return;
      setState(() => _fx = true);
      await Future.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      setState(() => _fx = false);
      await Future.delayed(const Duration(milliseconds: 700));
    }

    if (!mounted) return;
    setState(() => _shooting = false);
    if (booth.shots.isNotEmpty) {
      Navigator.pushReplacement(context, fadeRoute(const ResultScreen()));
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = booth.frame.accent;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0B1F),
      body: SafeArea(
        child: _error != null ? _errorView() : _body(accent),
      ),
    );
  }

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(_error!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        GradientButton('Coba Lagi', onTap: () {
          setState(() => _error = null);
          _init();
        }),
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kembali')),
      ]),
    ),
  );

  Widget _timerButton() {
    return GestureDetector(
      onTap: _shooting ? null : () => setState(booth.cycleTimer),
      child: Opacity(
        opacity: _shooting ? 0.4 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
              booth.timerSeconds == 0
                  ? Icons.timer_off_rounded
                  : Icons.timer_rounded,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(_timerLabel,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ),
      ),
    );
  }

  Widget _body(Color accent) {
    final ctrl = _ctrl;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(children: [
            IconButton(
                onPressed: _shooting ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded)),
            _timerButton(),
            const Spacer(),
            Flexible(
              flex: 3,
              child: Text('${booth.frame.emoji} ${booth.frame.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            const Spacer(),
            IconButton(
                onPressed:
                _isFront ? null : () => setState(() => _flash = !_flash),
                icon: Icon(
                    _flash ? Icons.flash_on_rounded : Icons.flash_off_rounded)),
            IconButton(
                onPressed: _shooting ? null : _flip,
                icon: const Icon(Icons.flip_camera_android_rounded)),
          ]),
        ),
        const Spacer(),

        // Viewfinder 4:3 (sama dengan rasio foto di hasil)
        Padding(
          padding: const EdgeInsets.all(16),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: accent, width: 4),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(fit: StackFit.expand, children: [
                  if (ctrl != null && ctrl.value.isInitialized)
                    ColorFiltered(
                      colorFilter: booth.filter.colorFilter,
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: ctrl.value.previewSize!.height,
                          height: ctrl.value.previewSize!.width,
                          child: CameraPreview(ctrl),
                        ),
                      ),
                    )
                  else
                    const Center(child: CircularProgressIndicator()),
                  if (_countdown > 0)
                    Center(
                      child: Text('$_countdown',
                          style: const TextStyle(
                              fontSize: 120,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              shadows: [
                                Shadow(blurRadius: 16, color: Colors.black54)
                              ])),
                    ),
                  IgnorePointer(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 150),
                      opacity: _fx ? 0.9 : 0,
                      child: Container(color: Colors.white),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),

        Text(
          _shooting
              ? 'Foto ${booth.shots.length + 1} dari ${booth.shotCount} — smile! 😎'
              : 'Tekan tombol untuk mulai (${booth.shotCount} foto, timer $_timerLabel)',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
        ),
        const SizedBox(height: 12),

        // Thumbnail foto yang sudah diambil (ikut berfilter)
        SizedBox(
          height: 64,
          child: ListenableBuilder(
            listenable: booth,
            builder: (_, __) => ListView(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              children: [
                for (final s in booth.shots)
                  ColorFiltered(
                    colorFilter: booth.filter.colorFilter,
                    child: Container(
                      width: 64,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: accent, width: 2),
                        image: DecorationImage(
                            image: MemoryImage(s.bytes), fit: BoxFit.cover),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const Spacer(),

        // Pilihan filter
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: PhotoFilter.all.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final f = PhotoFilter.all[i];
              return ChoiceChip(
                label: Text('${f.emoji} ${f.label}'),
                selected: booth.filter == f,
                onSelected: _shooting
                    ? null
                    : (_) => setState(() => booth.selectFilter(f)),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Tombol shutter
        GestureDetector(
          onTap: _shooting ? null : _sequence,
          child: Container(
            width: 84,
            height: 84,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 5)),
            child: Container(
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _shooting ? Colors.grey : kPink),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}