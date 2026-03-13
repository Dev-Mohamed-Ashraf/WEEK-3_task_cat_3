import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:week_tow/screens/auth_screens/login.dart';
import 'package:week_tow/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<Offset> _slideAnimation;

  final String _fullTextStr = " CAT Reloaded";
  String _displayedText = "";
  int _currentIndex = 0;
  Timer? _textTimer;
  bool _showText = false;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      duration: const Duration(seconds: 1, milliseconds: 500),
      vsync: this,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -3), end: Offset.zero).animate(
          CurvedAnimation(parent: _logoController, curve: Curves.bounceOut),
        );

    _startAnimationSequence();

    Future.delayed(const Duration(seconds: 4, milliseconds: 500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Login()),
        );
      }
    });
  }

  void _startAnimationSequence() async {
    await _logoController.forward();
    setState(() {
      _showText = true;
    });
    _startTypewriterEffect();
  }

  void _startTypewriterEffect() {
    _textTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_currentIndex < _fullTextStr.length) {
        setState(() {
          _displayedText = _fullTextStr.substring(0, _currentIndex + 1);
          _currentIndex++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SlideTransition(
              position: _slideAnimation,
              child: Image.asset(
                'assets/logo1.png',
                width: 120,
                color: AppColors.red,
              ),
            ),
            const SizedBox(width: 10),
            if (_showText)
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: _displayedText.length >= 4
                          ? " CAT"
                          : _displayedText,
                      style: GoogleFonts.lato(
                        color: AppColors.red,
                        fontSize: 35,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_displayedText.length > 4)
                      TextSpan(
                        text: _displayedText.substring(4),
                        style: GoogleFonts.lato(
                          color: AppColors.red,
                          fontSize: 30,
                          fontWeight: null,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
