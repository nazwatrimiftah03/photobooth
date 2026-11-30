import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/photo_filter.dart';
import '../models/placed_sticker.dart';
import '../models/sticker_catalog.dart';
import '../services/frame_renderer.dart';
import '../services/photo_store.dart';
import '../services/sticker_baker.dart';
import '../state/booth_state.dart';
import '../theme.dart';
import 'camera_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  Uint8List? _png;
  Size _imgSize = const Size(800, 1000);
  PhotoItem? _saved;
  bool _busy = false;

  final List<PlacedSticker> _stickers = [];
  int _nextId = 1;
  int? _selectedId;
  double _startScale = 1, _startAngle = 0;
  final _rnd = Random();

  @override
  void initState() {
    super.initState();
    _render();
  }

  // ---------- Render strip ----------
  Future<void> _render() async {
    setState(() { _png = null; _saved = null; });
    final bytes = await FrameRenderer.compose(
        List.of(booth.shots), booth.frame, booth.caption);
    // ukuran gambar dibaca dari header PNG (lebar di byte 16, tinggi di byte 20)
    final bd = ByteData.sublistView(bytes);
    final size = Size(bd.getUint32(16).toDouble(), bd.getUint32(20).toDouble());
    if (!mounted) return;
    setState(() { _png = bytes; _imgSize = size; });
  }

  // ---------- Stiker ----------
  void _addSticker(String emoji) {
    setState(() {
      final s = PlacedSticker(
        _nextId++,
        emoji,
        dx: 0.5 + (_rnd.nextDouble() - 0.5) * 0.3,
        dy: 0.5 + (_rnd.nextDouble() - 0.5) * 0.3,
        angle: (_rnd.nextDouble() - 0.5) * 0.4,
      );
      _stickers.add(s);
      _selectedId = s.id;
      _saved = null;
    });
  }

  void _removeSticker(PlacedSticker s) {
    setState(() {
      _stickers.remove(s);
      if (_selectedId == s.id) _selectedId = null;
      _saved = null;
    });
  }

  void _clearStickers() {
    setState(() {
      _stickers.clear();
      _selectedId = null;
      _saved = null;
    });
  }

  void _openPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF211D40),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.5,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              const Text('Pilih stiker',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              for (final entry in stickerCatalog.entries) ...[
                const SizedBox(height: 16),
                Text(entry.key,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final e in entry.value)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.pop(ctx);
                          _addSticker(e);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(e, style: const TextStyle(fontSize: 30)),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stickerWidget(PlacedSticker s, double dw, double dh) {
    final fs = PlacedSticker.baseFraction * dw * s.scale;
    final box = fs * 1.4;
    final selected = s.id == _selectedId;

    return Positioned(
      key: ValueKey(s.id),
      left: s.dx * dw - box / 2,
      top: s.dy * dh - box / 2,
      width: box,
      height: box,
      child: Transform.rotate(
        angle: s.angle,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _selectedId = s.id),
          onScaleStart: (_) {
            _startScale = s.scale;
            _startAngle = s.angle;
            setState(() => _selectedId = s.id);
          },
          onScaleUpdate: (d) {
            setState(() {
              s.dx = (s.dx + d.focalPointDelta.dx / dw).clamp(0.0, 1.0);
              s.dy = (s.dy + d.focalPointDelta.dy / dh).clamp(0.0, 1.0);
              s.scale = (_startScale * d.scale).clamp(0.4, 4.0);
              s.angle = _startAngle + d.rotation;
              _saved = null;
            });
          },
          child: Stack(alignment: Alignment.center, children: [
            if (selected)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            Text(s.emoji, style: TextStyle(fontSize: fs)),
            if (selected)
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => _removeSticker(s),
                  child: const CircleAvatar(
                    radius: 11,
                    backgroundColor: kPink,
                    child: Icon(Icons.close_rounded,
                        size: 14, color: Colors.white),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  // ---------- Simpan & share ----------
  Future<PhotoItem?> _ensureSaved({bool toast = false}) async {
    if (_saved != null) {
      if (toast) _msg('Sudah tersimpan ✅');
      return _saved;
    }
    if (_png == null) return null;
    setState(() { _busy = true; _selectedId = null; });

    final bytes = await StickerBaker.bake(_png!, _stickers);
    final (item, galleryOk) = await PhotoStore.save(bytes, booth.frame.label);

    if (!mounted) return item;
    setState(() { _saved = item; _busy = false; });
    if (toast) {
      _msg(galleryOk
          ? 'Tersimpan di galeri HP ✅'
          : 'Tersimpan di aplikasi (izin galeri ditolak)');
    }
    return item;
  }

  Future<void> _share() async {
    final item = await _ensureSaved();
    if (item == null) return;
    await Share.shareXFiles([XFile(item.path)], text: 'Dari SweetBooth 📸');
  }

  void _msg(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final ready = _png != null && !_busy;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kAppGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const Text('Abadikan Momen! 🎉',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              // Panggung: gambar + stiker
              Expanded(
                child: _png == null
                    ? const Center(child: CircularProgressIndicator())
                    : LayoutBuilder(builder: (context, box) {
                  final aspect = _imgSize.width / _imgSize.height;
                  var dw = box.maxWidth;
                  var dh = dw / aspect;
                  if (dh > box.maxHeight) {
                    dh = box.maxHeight;
                    dw = dh * aspect;
                  }
                  return Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: dw,
                        height: dh,
                        child: Stack(children: [
                          Positioned.fill(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedId = null),
                              child: Image.memory(_png!,
                                  fit: BoxFit.fill),
                            ),
                          ),
                          for (final s in _stickers)
                            _stickerWidget(s, dw, dh),
                        ]),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),

              // Tombol stiker
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: ready ? _openPicker : null,
                    icon: const Icon(Icons.emoji_emotions_rounded, size: 18),
                    label: const Text('Tambah Stiker'),
                  ),
                ),
                if (_stickers.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: ready ? _clearStickers : null,
                    child: const Text('Hapus semua'),
                  ),
                ],
              ]),
              if (_stickers.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Seret = pindah • Cubit = besar/kecil • Putar 2 jari = miring',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.6)),
                  ),
                ),
              const SizedBox(height: 8),

              // Pilihan filter
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: PhotoFilter.all.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final f = PhotoFilter.all[i];
                    return ChoiceChip(
                      label: Text('${f.emoji} ${f.label}'),
                      selected: booth.filter == f,
                      onSelected: _busy
                          ? null
                          : (_) {
                        if (booth.filter == f) return;
                        booth.selectFilter(f);
                        _render();
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () {
                      booth.clearShots();
                      Navigator.pushReplacement(
                          context, fadeRoute(const CameraScreen()));
                    },
                    child: const Text('Ulangi'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: ready ? () => _ensureSaved(toast: true) : null,
                    child: const Text('Simpan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: kPink),
                    onPressed: ready ? _share : null,
                    child: const Text('Share'),
                  ),
                ),
              ]),
              TextButton(
                onPressed: () =>
                    Navigator.popUntil(context, (r) => r.isFirst),
                child: const Text('Kembali '),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}