import 'package:flutter/material.dart';
import '../theme.dart';
import 'frame_screen.dart';
import 'gallery_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat(reverse: true);

  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kAppGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Spacer(),
                ScaleTransition(
                  scale: Tween(begin: 1.0, end: 1.08).animate(
                      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(48),
                    child: Image.asset('assets/icon/icon.png',
                        width: 170, height: 170),
                  ),
                ),
                const SizedBox(height: 36),
                const Text('SweetBooth',
                    style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  'sweet for love ✨\n',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7), fontSize: 15),
                ),
                const Spacer(),
                GradientButton(' Mulai ',
                    onTap: () => Navigator.push(
                        context, fadeRoute(const FrameScreen()))),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28))),
                    onPressed: () => Navigator.push(
                        context, fadeRoute(const GalleryScreen())),
                    icon: const Icon(Icons.photo_library_rounded),
                    label: const Text('Galeri Foto',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}