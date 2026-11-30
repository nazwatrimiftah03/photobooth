import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800))
    ..forward();

  late final Animation<double> _logoScale = Tween(begin: 0.4, end: 1.0)
      .animate(CurvedAnimation(
      parent: _c, curve: const Interval(0, 0.55, curve: Curves.elasticOut)));
  late final Animation<double> _logoFade = CurvedAnimation(
      parent: _c, curve: const Interval(0, 0.3, curve: Curves.easeOut));
  late final Animation<double> _textFade = CurvedAnimation(
      parent: _c, curve: const Interval(0.5, 0.85, curve: Curves.easeOut));
  late final Animation<Offset> _textSlide = Tween(
      begin: const Offset(0, 0.4), end: Offset.zero)
      .animate(CurvedAnimation(
      parent: _c, curve: const Interval(0.5, 0.85, curve: Curves.easeOut)));

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, fadeRoute(const HomeScreen()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: kLogoGradient),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(56),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 40,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(56),
                      child: Image.asset('assets/icon/icon.png',
                          width: 190, height: 190),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FadeTransition(
                opacity: _textFade,
                child: SlideTransition(
                  position: _textSlide,
                  child: Column(children: [
                    const Text('SweetBooth',
                        style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('Abadikan momen manismu 🍬',
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.white.withValues(alpha: 0.85))),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}