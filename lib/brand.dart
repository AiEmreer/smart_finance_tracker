import 'dart:async';

import 'package:flutter/material.dart';

class BrandSplash extends StatefulWidget {
  const BrandSplash({super.key, required this.child});
  final Widget child;
  static const duration = Duration(seconds: 12);

  @override
  State<BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<BrandSplash> {
  Timer? _timer;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _timer = Timer(BrandSplash.duration, _continue);
    });
  }

  void _continue() {
    _timer?.cancel();
    if (mounted && !_ready) setState(() => _ready = true);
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
                  'Smart Financial Tracker\nis a venture by',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFD1FAE5),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Emre Erginler.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: _continue,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFD1FAE5),
                  ),
                  child: const Text('Devam et'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
