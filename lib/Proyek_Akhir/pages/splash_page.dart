import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'app_gate.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.appState});
  final AppState appState;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => AppGate(appState: widget.appState),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF174A78),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: Image(image: AssetImage('assets/branding/rakyat_bersuara_mark.png')),
              ),
              SizedBox(height: 24),
              Text(
                'Rakyat Bersuara',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Sampaikan Aspirasi, Kawal Perubahan.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(height: 34),
              SizedBox(
                width: 25,
                height: 25,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
