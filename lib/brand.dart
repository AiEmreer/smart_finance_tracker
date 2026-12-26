import 'dart:async';

import 'package:flutter/material.dart';

class BrandSplash extends StatefulWidget {
  const BrandSplash({super.key, required this.child});
  final Widget child;

  @override
  State<BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<BrandSplash> {
  Timer? _timer;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return widget.child;
    return Scaffold(
      backgroundColor: const Color(0xFF0D766E),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/brand_logo.png',
                  width: 144,
                  height: 144,
                  semanticLabel: 'Cüzdanım logosu',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Cüzdanım',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Smart Financial Tracker is a venture by Emre Erginler.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFD1FAE5),
                    fontSize: 14,
                    height: 1.5,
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
