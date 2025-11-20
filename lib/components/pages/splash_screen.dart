import 'package:flutter/material.dart';

import '../common/logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    Future.delayed(const Duration(milliseconds: 2400), () {
      widget.onFinished?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE5E7EB), Color(0xFFC7D2FE)],
          ),
        ),
        child: FadeTransition(
          opacity: _controller.drive(CurveTween(curve: Curves.easeOut)),
          child: const Center(
            child: Logo(size: LogoSize.large, showText: true),
          ),
        ),
      ),
    );
  }
}
