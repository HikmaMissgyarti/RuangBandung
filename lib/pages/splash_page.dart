import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/bandung_scene.dart';
import 'main_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainPage()));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: CustomPaint(
          painter: BandungScene(),
          child: SizedBox.expand(
            child: Align(
              alignment: Alignment(0, -.1),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('RuangBandung', style: TextStyle(fontSize: 34, color: Colors.white, fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text('Jelajahi Wisata dan Budaya Kota Bandung', style: TextStyle(color: Colors.white)),
              ]),
            ),
          ),
        ),
      );
}
