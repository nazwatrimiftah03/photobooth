import 'package:flutter/material.dart';
import '../models/booth_frame.dart';
import '../models/booth_layout.dart';
import '../services/frame_renderer.dart';
import '../state/booth_state.dart';
import '../theme.dart';
import 'camera_screen.dart';

class FrameScreen extends StatefulWidget {
  const FrameScreen({super.key});
  @override
  State<FrameScreen> createState() => _FrameScreenState();
}

class _FrameScreenState extends State<FrameScreen> {
  String _cat = 'Semua';

  List<BoothFrame> get _filtered => _cat == 'Semua'
      ? BoothFrame.all
      : BoothFrame.all.where((f) => f.category == _cat).toList();

  int _count(String cat) => cat == 'Semua'
      ? BoothFrame.all.length
      : BoothFrame.all.where((f) => f.category == cat).length;

  @override
  Widget build(BuildContext context) {
    final frames = _filtered;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kAppGradient),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: booth,
            builder: (context, _) => SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded)),
                    const Text('Pilih Frame',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                  ]),
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 4),
                    child: Text(
                      'Terpilih: ${booth.frame.emoji} ${booth.frame.label}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tab kategori
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: BoothFrame.categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final cat = BoothFrame.categories[i];
                        return ChoiceChip(
                          label: Text('$cat (${_count(cat)})'),
                          selected: _cat == cat,
                          onSelected: (_) => setState(() => _cat = cat),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Grid frame
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: GridView.builder(
                      key: ValueKey(_cat),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: frames.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.6,
                      ),
                      itemBuilder: (_, i) {
                        final f = frames[i];
                        return _FrameCard(
                          frame: f,
                          selected: f == booth.frame,
                          onTap: () => booth.selectFrame(f),
                        );
                      },
                    ),
                  ),

                  // ---------- Layout ----------
                  const SizedBox(height: 24),
                  const Text('Layout',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(children: [
                    for (final l in BoothLayout.values) ...[
                      Expanded(
                        child: _LayoutCard(
                          layout: l,
                          selected: booth.layout == l,
                          onTap: () => booth.selectLayout(l),
                        ),
                      ),
                      if (l != BoothLayout.values.last)
                        const SizedBox(width: 10),
                    ],
                  ]),

                  const SizedBox(height: 20),
                  TextFormField(
                    initialValue: booth.caption,
                    maxLength: 28,
                    onChanged: booth.setCaption,
                    decoration: InputDecoration(
                      labelText: 'Caption (tampil di bawah foto)',
                      counterText: '',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Jumlah foto',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 10, children: [
                    for (final n in booth.layout.counts)
                      ChoiceChip(
                        label: Text('$n foto'),
                        selected: booth.shotCount == n,
                        onSelected: booth.layout.counts.length == 1
                            ? null
                            : (_) => booth.setShotCount(n),
                      ),
                  ]),
                  const SizedBox(height: 28),
                  GradientButton('Lanjut →', onTap: () {
                    booth.clearShots();
                    Navigator.push(context, fadeRoute(const CameraScreen()));
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- Kartu layout dengan ikon mini ----------
class _LayoutCard extends StatelessWidget {
  final BoothLayout layout;
  final bool selected;
  final VoidCallback onTap;
  const _LayoutCard(
      {required this.layout, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? kPurple.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: selected ? Colors.white : Colors.white24,
              width: selected ? 2.5 : 1),
        ),
        child: Column(children: [
          SizedBox(
            height: 54,
            width: 54,
            child: CustomPaint(painter: _LayoutIconPainter(layout)),
          ),
          const SizedBox(height: 8),
          Text(layout.label,
              style: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

class _LayoutIconPainter extends CustomPainter {
  final BoothLayout layout;
  _LayoutIconPainter(this.layout);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = Colors.white;
    void box(Rect r, [double angle = 0]) {
      canvas.save();
      canvas.translate(r.center.dx, r.center.dy);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height),
            const Radius.circular(3)),
        p,
      );
      canvas.restore();
    }

    switch (layout) {
      case BoothLayout.strip:
        for (var i = 0; i < 4; i++) {
          box(Rect.fromLTWH(s.width * 0.22, 2 + i * 13.0, s.width * 0.56, 11));
        }
      case BoothLayout.grid:
        for (var r = 0; r < 2; r++) {
          for (var c = 0; c < 2; c++) {
            box(Rect.fromLTWH(3 + c * 26.0, 3 + r * 26.0, 22, 22));
          }
        }
      case BoothLayout.collage:
        box(const Rect.fromLTWH(4, 4, 28, 20), -0.12);
        box(const Rect.fromLTWH(22, 18, 28, 20), 0.12);
        box(const Rect.fromLTWH(6, 32, 28, 20), -0.08);
    }
  }

  @override
  bool shouldRepaint(covariant _LayoutIconPainter old) => old.layout != layout;
}

// ---------- Kartu frame ----------
class _BgPainter extends CustomPainter {
  final BoothFrame frame;
  _BgPainter(this.frame);

  @override
  void paint(Canvas canvas, Size size) =>
      FrameRenderer.drawBackground(canvas, size, frame, scale: 0.45);

  @override
  bool shouldRepaint(covariant _BgPainter old) => old.frame != frame;
}

class _FrameCard extends StatelessWidget {
  final BoothFrame frame;
  final bool selected;
  final VoidCallback onTap;
  const _FrameCard(
      {required this.frame, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? Colors.white : Colors.white24,
              width: selected ? 3 : 1),
          boxShadow: selected
              ? [BoxShadow(color: frame.accent.withValues(alpha: 0.6), blurRadius: 14)]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(fit: StackFit.expand, children: [
            CustomPaint(painter: _BgPainter(frame)),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: frame.mat,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: frame.accent, width: 1.5),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: frame.accent.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        alignment: Alignment.center,
                        child: i == 1
                            ? Text(frame.emoji,
                            style: const TextStyle(fontSize: 18))
                            : null,
                      ),
                    ),
                  ),
                Text(frame.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: frame.text,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ]),
            ),
            if (selected)
              const Positioned(
                top: 6,
                right: 6,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.check_rounded, size: 14, color: kPurple),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}