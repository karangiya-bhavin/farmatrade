import 'dart:async';
import 'dart:math' as math;

import 'package:farmatrade/screens/onboarding_screen/onboarding_1.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _taglineColor = Color(0xFF737373);
  static const _splashDuration = Duration(seconds: 3);

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _navigationTimer = Timer(_splashDuration, () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const Onboarding1(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image(
                      image: AssetImage(
                        'assets/images/splash_screen/Farma_Trade_Logo 1.png',
                      ),
                      width: 124,
                      height: 124,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 0),
                    Image(
                      image: AssetImage(
                        'assets/images/splash_screen/Word Mark 1.png',
                      ),
                      width: 300,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 0),
                    Text(
                      'Buy fresh. Sell smart.',
                      style: TextStyle(
                        color: _taglineColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 28),
                  child: _LoadingDots(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  static const _dotCount = 3;
  static const _animationDuration = Duration(milliseconds: 1400);
  static const _primaryPurple = Color(0xFF6D28D9);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _animationDuration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_dotCount, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            var phase = (_controller.value - (index * 0.2)) % 1.0;
            if (phase < 0) {
              phase += 1.0;
            }

            final wave = phase <= 0.5 ? math.sin(phase / 0.5 * math.pi) : 0.0;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Transform.scale(
                scale: 1.0 + (0.28 * wave),
                child: Opacity(opacity: 0.45 + (0.55 * wave), child: child),
              ),
            );
          },
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: _primaryPurple,
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }
}
