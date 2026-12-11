
import 'dart:async';
import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import '../services/onboarding_service.dart';

import 'main_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  Timer? _timer;

  // ==========================================
  // INITIALISE SPLASH SCREEN
  // ==========================================

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();

    _timer = Timer(
      const Duration(milliseconds: 2500),
      _checkOnboardingStatus,
    );
  }

  // ==========================================
  // CHECK ONBOARDING STATUS
  // ==========================================

  Future<void> _checkOnboardingStatus() async {
    bool completed = false;

    try {
      completed =
      await OnboardingService.isCompleted();
    } catch (error) {
      debugPrint(
        'Unable to load onboarding status: $error',
      );
    }

    if (!mounted) return;

    if (completed) {
      // Existing user
      _openHomeScreen();
    } else {
      // First-time user
      _openOnboardingScreen();
    }
  }

  // ==========================================
  // OPEN ONBOARDING SCREEN
  // ==========================================

  void _openOnboardingScreen() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration:
        const Duration(milliseconds: 500),

        pageBuilder: (
            context,
            animation,
            secondaryAnimation,
            ) {
          return OnboardingScreen(
            onCompleted: () async {
              await OnboardingService
                  .completeOnboarding();

              if (!context.mounted) return;

              Navigator.of(context).pushReplacement(
                PageRouteBuilder(
                  transitionDuration:
                  const Duration(
                    milliseconds: 500,
                  ),

                  pageBuilder: (
                      context,
                      animation,
                      secondaryAnimation,
                      ) {
                    return const MainScreen();
                  },

                  transitionsBuilder: (
                      context,
                      animation,
                      secondaryAnimation,
                      child,
                      ) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                ),
              );
            },
          );
        },

        transitionsBuilder: (
            context,
            animation,
            secondaryAnimation,
            child,
            ) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  // ==========================================
  // OPEN HOME SCREEN
  // ==========================================

  void _openHomeScreen() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration:
        const Duration(milliseconds: 500),

        pageBuilder: (
            context,
            animation,
            secondaryAnimation,
            ) {
          return const MainScreen();
        },

        transitionsBuilder: (
            context,
            animation,
            secondaryAnimation,
            child,
            ) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // ==========================================
  // SPLASH SCREEN DESIGN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,

            colors: [
              AppTheme.textDark,
              AppTheme.navy,
              AppTheme.primary,
            ],
          ),
        ),

        child: Stack(
          alignment: Alignment.center,

          children: [

            // Decorative background circles
            Positioned(
              top: -100,
              right: -80,

              child: Container(
                width: 280,
                height: 280,

                decoration: const BoxDecoration(
                  color: Color(0x09FFFFFF),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              bottom: -120,
              left: -90,

              child: Container(
                width: 320,
                height: 320,

                decoration: const BoxDecoration(
                  color: Color(0x1090E0EF),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [

                  const Spacer(flex: 3),

                  // Animated logo and app name
                  FadeTransition(
                    opacity: _fadeAnimation,

                    child: ScaleTransition(
                      scale: _scaleAnimation,

                      child: Column(
                        children: [

                          Container(
                            width: 120,
                            height: 120,

                            decoration: BoxDecoration(
                              gradient:
                              const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,

                                colors: [
                                  AppTheme.iceBlue,
                                  AppTheme.secondary,
                                  AppTheme.primary,
                                ],
                              ),

                              borderRadius:
                              BorderRadius.circular(35),

                              border: Border.all(
                                color:
                                const Color(0x5590E0EF),
                                width: 1.5,
                              ),

                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x50000000),
                                  blurRadius: 35,
                                  offset: Offset(0, 15),
                                ),

                                BoxShadow(
                                  color: Color(0x3000B4D8),
                                  blurRadius: 45,
                                ),
                              ],
                            ),

                            child: const Icon(
                              Icons.water_drop_rounded,
                               size: 76,

                              shadows: [
                                Shadow(
                                  color: Color(0x500077B6),
                                  blurRadius: 10,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 30),

                          const Text(
                            'WaterBuddy.',

                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -1.5,
                            ),
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            'Your daily hydration journal',

                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.iceBlue,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 2),

                  const SizedBox(
                    width: 80,

                    child: LinearProgressIndicator(
                      minHeight: 3,

                      backgroundColor:
                      Color(0x30FFFFFF),

                      valueColor:
                      AlwaysStoppedAnimation<Color>(
                        AppTheme.iceBlue,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Getting things ready...',

                    style: TextStyle(
                      color: AppTheme.iceBlue,
                      fontSize: 12,
                    ),
                  ),

                  const Spacer(),

                  const Text(
                    'WATERBUDDY  •  V1.0',

                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
