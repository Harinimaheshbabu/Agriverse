import 'package:flutter/material.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacementNamed(context, "/signIn");
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF75A66F), // Main background color
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              /// **TITLE**
              Text(
                l10n.appTitle.toUpperCase(),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF2E8C6),
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 30),

              /// **LOGO**
              SizedBox(
                width: 180,
                child: Image.asset(
                  "assets/images/log.png",
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 30),

              /// **TAGLINE**
              Text(
                l10n.farmBright,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF2E8C6),
                ),
              ),
              Text(
                l10n.harvestRight,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF2E8C6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

