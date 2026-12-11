
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onCompleted,
  });

  final Future<void> Function() onCompleted;

  @override
  State<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState
    extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {

  final PageController _pageController =
  PageController();

  late final AnimationController
  _animationController;

  int _currentPage = 0;

  bool _isCompleting = false;

  static const Color oceanBlue =
  Color(0xFF0077B6);

  static const Color aquaBlue =
  Color(0xFF48CAE4);

  static const Color iceBlue =
  Color(0xFF90E0EF);

  // ==========================================
  // ONBOARDING CONTENT
  // ==========================================

  static const List<_OnboardingData> _pages = [
    _OnboardingData(
      label: '01 / DISCOVER',

      title: 'Every Drop,\nRecorded.',

      description:
      'Your daily water records, organised '
          'beautifully in one place.',

      illustration: 0,
    ),

    _OnboardingData(
      label: '02 / ORGANISE',

      title: 'Your Day,\nYour Rhythm.',

      description:
      'Personal reminders and meaningful '
          'insights into your daily routine.',

      illustration: 1,
    ),

    _OnboardingData(
      label: '03 / PERSONALISE',

      title: 'Make It Yours.',

      description:
      'Personalise your experience with custom '
          'themes, preferences and optional '
          'secure access.',

      illustration: 2,
    ),
  ];

  // ==========================================
  // INITIALISE ANIMATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,

      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _pageController.dispose();

    _animationController.dispose();

    super.dispose();
  }

  // ==========================================
  // NEXT PAGE
  // ==========================================

  Future<void> _nextPage() async {
    if (_isCompleting) return;

    HapticFeedback.selectionClick();

    if (_currentPage == _pages.length - 1) {
      await _completeOnboarding();

      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 400),

      curve: Curves.easeInOutCubic,
    );
  }

  // ==========================================
  // PREVIOUS PAGE
  // ==========================================

  Future<void> _previousPage() async {
    if (_currentPage == 0 || _isCompleting) {
      return;
    }

    HapticFeedback.selectionClick();

    await _pageController.previousPage(
      duration: const Duration(milliseconds: 400),

      curve: Curves.easeInOutCubic,
    );
  }

  // ==========================================
  // COMPLETE ONBOARDING
  // ==========================================

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;

    setState(() {
      _isCompleting = true;
    });

    try {
      await widget.onCompleted();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to complete setup. '
                'Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCompleting = false;
        });
      }
    }
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C2035),

      body: Stack(
        fit: StackFit.expand,

        children: [
          // Ocean gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,

                colors: [
                  Color(0xFF123B63),
                  Color(0xFF0C2035),
                  Color(0xFF081522),
                ],
              ),
            ),
          ),

          // Background decorative bubbles
          const Positioned(
            top: -70,
            right: -65,

            child: _GlowCircle(
              size: 230,
              color: Color(0x1600B4D8),
            ),
          ),

          const Positioned(
            bottom: -85,
            left: -90,

            child: _GlowCircle(
              size: 260,
              color: Color(0x160077B6),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                24, 16, 24, 16,
              ),

              child: Column(
                children: [
                  _buildHeader(),

                  const SizedBox(height: 10),

                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,

                      itemCount: _pages.length,

                      physics: _isCompleting
                          ? const NeverScrollableScrollPhysics()
                          : const PageScrollPhysics(),

                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },

                      itemBuilder: (context, index) {
                        return _buildPage(
                          _pages[index],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildPageIndicators(),

                  const SizedBox(height: 24),

                  _buildNavigationButtons(),

                  const SizedBox(height: 18),

                  Text(
                    'WATERBUDDY  •  V1.0',

                    style: TextStyle(
                      color: iceBlue.withValues(
                        alpha: 0.65,
                      ),

                      fontSize: 10,
                      letterSpacing: 2.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),

            gradient: const LinearGradient(
              colors: [
                aquaBlue,
                oceanBlue,
              ],
            ),
          ),

          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),

            child: Image.asset(
              'assets/images/waterbuddy_logo.png',

              fit: BoxFit.cover,

              errorBuilder:
                  (context, error, stackTrace) {
                return const Icon(
                  Icons.water_drop_rounded,

                  size: 25,
                  color: Colors.white,
                );
              },
            ),
          ),
        ),

        const SizedBox(width: 10),

        const Expanded(
          child: Text(
            'WaterBuddy.',

            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),
        ),

        TextButton(
          onPressed: _isCompleting
              ? null
              : _completeOnboarding,

          child: const Text(
            'Skip',

            style: TextStyle(
              color: iceBlue,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // ONBOARDING PAGE
  // ==========================================

  Widget _buildPage(_OnboardingData data) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationSize = math.min(
          290.0,
          constraints.maxWidth,
        );

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),

            child: Column(
              mainAxisAlignment:
              MainAxisAlignment.center,

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Center(
                  child: SizedBox(
                    width: illustrationSize,
                    height: illustrationSize,

                    child: AnimatedBuilder(
                      animation: _animationController,

                      builder: (context, child) {
                        final reducedMotion =
                            MediaQuery.of(context)
                                .disableAnimations;

                        return CustomPaint(
                          painter: _OceanIllustrationPainter(
                            illustration: data.illustration,

                            animation: reducedMotion
                                ? 0
                                : _animationController.value,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),

                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(20),

                    color: iceBlue.withValues(
                      alpha: 0.08,
                    ),

                    border: Border.all(
                      color: iceBlue.withValues(
                        alpha: 0.20,
                      ),
                    ),
                  ),

                  child: Text(
                    data.label,

                    style: const TextStyle(
                      color: iceBlue,
                      fontSize: 10,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 17),

                Text(
                  data.title,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    height: 1.12,
                    letterSpacing: -1.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  data.description,

                  style: const TextStyle(
                    color: Color(0xFFB5D4E5),
                    fontSize: 15,
                    height: 1.7,
                    fontWeight: FontWeight.w400,
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // PAGE INDICATORS
  // ==========================================

  Widget _buildPageIndicators() {
    return Row(
      children: [
        ...List.generate(
          _pages.length,

              (index) {
            final active = index == _currentPage;

            return Semantics(
              label: 'Page ${index + 1}',
              selected: active,
              button: true,

              child: GestureDetector(
                onTap: _isCompleting
                    ? null
                    : () {
                  _pageController.animateToPage(
                    index,

                    duration: const Duration(
                      milliseconds: 350,
                    ),

                    curve: Curves.easeInOut,
                  );
                },

                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    0, 14, 10, 14,
                  ),

                  child: AnimatedContainer(
                    duration: const Duration(
                      milliseconds: 250,
                    ),

                    width: active ? 30 : 8,
                    height: 7,

                    decoration: BoxDecoration(
                      color: active
                          ? aquaBlue
                          : const Color(0xFF426078),

                      borderRadius:
                      BorderRadius.circular(10),

                      boxShadow: active
                          ? [
                        BoxShadow(
                          color: aquaBlue.withValues(
                            alpha: 0.4,
                          ),

                          blurRadius: 10,
                        ),
                      ]
                          : null,
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        const Spacer(),

        Text(
          '${_currentPage + 1} / ${_pages.length}',

          style: const TextStyle(
            color: iceBlue,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // BACK AND NEXT BUTTONS
  // ==========================================

  Widget _buildNavigationButtons() {
    final lastPage =
        _currentPage == _pages.length - 1;

    return Row(
      children: [
        if (_currentPage > 0) ...[
          SizedBox(
            width: 57,
            height: 57,

            child: OutlinedButton(
              onPressed: _isCompleting
                  ? null
                  : _previousPage,

              style: OutlinedButton.styleFrom(
                foregroundColor: iceBlue,

                padding: EdgeInsets.zero,

                side: BorderSide(
                  color: iceBlue.withValues(
                    alpha: 0.5,
                  ),
                ),

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(19),
                ),
              ),

              child: const Icon(
                Icons.arrow_back_rounded,
              ),
            ),
          ),

          const SizedBox(width: 12),
        ],

        Expanded(
          child: Container(
            height: 57,

            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0096C7),
                  Color(0xFF0077B6),
                ],
              ),

              borderRadius:
              BorderRadius.circular(19),

              boxShadow: [
                BoxShadow(
                  color: oceanBlue.withValues(
                    alpha: 0.30,
                  ),

                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),

            child: ElevatedButton(
              onPressed: _isCompleting
                  ? null
                  : _nextPage,

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,

                shadowColor: Colors.transparent,

                disabledBackgroundColor:
                Colors.transparent,

                foregroundColor: Colors.white,

                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(19),
                ),
              ),

              child: _isCompleting
                  ? const SizedBox(
                width: 23,
                height: 23,

                child: CircularProgressIndicator(
                  strokeWidth: 2.5,

                  color: Colors.white,
                ),
              )
                  : Row(
                mainAxisAlignment:
                MainAxisAlignment.center,

                children: [
                  Text(
                    lastPage
                        ? 'Get Started'
                        : 'Next',

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 12),

                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// ONBOARDING DATA MODEL
// ==========================================

class _OnboardingData {
  final String label;
  final String title;
  final String description;
  final int illustration;

  const _OnboardingData({
    required this.label,
    required this.title,
    required this.description,
    required this.illustration,
  });
}

// ==========================================
// DECORATIVE GLOW CIRCLE
// ==========================================

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,

      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

// ==========================================
// CUSTOM OCEAN ILLUSTRATIONS
// ==========================================

class _OceanIllustrationPainter
    extends CustomPainter {

  final int illustration;
  final double animation;

  const _OceanIllustrationPainter({
    required this.illustration,
    required this.animation,
  });

  static const Color aqua =
  Color(0xFF48CAE4);

  static const Color ice =
  Color(0xFF90E0EF);

  static const Color blue =
  Color(0xFF0077B6);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.scale(
      size.width / 300,
      size.height / 300,
    );

    final floatOffset = math.sin(
      animation * math.pi * 2,
    ) * 5;

    _drawBackdrop(canvas);

    _drawBubbles(canvas);

    canvas.save();

    canvas.translate(0, floatOffset);

    switch (illustration) {
      case 0:
        _drawWaterBottle(canvas);
        break;

      case 1:
        _drawReminder(canvas);
        break;

      case 2:
        _drawPersonalisation(canvas);
        break;
    }

    canvas.restore();

    canvas.restore();
  }

  // ==========================================
  // BACKGROUND HALO
  // ==========================================

  void _drawBackdrop(Canvas canvas) {
    const center = Offset(150, 150);

    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFF205B7F),
          Color(0xFF123B56),
          Color(0x00123B56),
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: 145,
        ),
      );

    canvas.drawCircle(
      center,
      145,
      glow,
    );

    canvas.drawCircle(
      center,
      119,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ice.withValues(alpha: 0.20),
    );

    canvas.drawCircle(
      center,
      105,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ice.withValues(alpha: 0.10),
    );

    canvas.drawOval(
      const Rect.fromLTWH(
        75, 270, 150, 15,
      ),

      Paint()
        ..color = Colors.black.withValues(
          alpha: 0.25,
        )
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          7,
        ),
    );
  }

  // ==========================================
  // FLOATING BUBBLES
  // ==========================================

  void _drawBubbles(Canvas canvas) {
    const bubbles = [
      [35.0, 70.0, 13.0],
      [249.0, 65.0, 9.0],
      [270.0, 180.0, 15.0],
      [32.0, 229.0, 8.0],
      [235.0, 245.0, 6.0],
      [64.0, 33.0, 5.0],
    ];

    for (int i = 0; i < bubbles.length; i++) {
      final bubble = bubbles[i];

      final dy = math.sin(
        animation * math.pi * 2 + i,
      ) * 7;

      final center = Offset(
        bubble[0],
        bubble[1] + dy,
      );

      final radius = bubble[2];

      canvas.drawCircle(
        center,
        radius,

        Paint()
          ..color = ice.withValues(
            alpha: 0.07,
          ),
      );

      canvas.drawCircle(
        center,
        radius,

        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = ice.withValues(
            alpha: 0.35,
          ),
      );

      canvas.drawCircle(
        center - Offset(
          radius * 0.3,
          radius * 0.3,
        ),

        radius * 0.17,

        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.65,
          ),
      );
    }
  }

  // ==========================================
  // PAGE 1: TRANSPARENT WATER BOTTLE
  // ==========================================

  void _drawWaterBottle(Canvas canvas) {
    final bottle = Path()
      ..moveTo(115, 55)
      ..lineTo(185, 55)
      ..lineTo(185, 77)
      ..quadraticBezierTo(215, 91, 215, 119)
      ..lineTo(215, 244)
      ..quadraticBezierTo(215, 260, 198, 260)
      ..lineTo(102, 260)
      ..quadraticBezierTo(85, 260, 85, 244)
      ..lineTo(85, 119)
      ..quadraticBezierTo(85, 91, 115, 77)
      ..close();

    canvas.save();

    canvas.clipPath(bottle);

    // Transparent glass
    final glassPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          ice.withValues(alpha: 0.40),
          ice.withValues(alpha: 0.06),
          ice.withValues(alpha: 0.25),
        ],
      ).createShader(
        const Rect.fromLTWH(
          85, 55, 130, 205,
        ),
      );

    canvas.drawPath(
      bottle,
      glassPaint,
    );

    // Animated water surface
    final waveOffset = math.sin(
      animation * math.pi * 2,
    ) * 5;

    final water = Path()
      ..moveTo(78, 147)
      ..quadraticBezierTo(
        110, 130 + waveOffset,
        150, 147,
      )
      ..quadraticBezierTo(
        190, 164 - waveOffset,
        222, 147,
      )
      ..lineTo(222, 270)
      ..lineTo(78, 270)
      ..close();

    final waterPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,

        colors: [
          Color(0xFF48CAE4),
          Color(0xFF0096C7),
          Color(0xFF0077B6),
        ],
      ).createShader(
        const Rect.fromLTWH(
          85, 130, 130, 135,
        ),
      );

    canvas.drawPath(
      water,
      waterPaint,
    );

    // Glass reflection
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(
          98, 110, 8, 128,
        ),

        const Radius.circular(4),
      ),

      Paint()
        ..color = Colors.white.withValues(
          alpha: 0.30,
        ),
    );

    // Bottle measurement marks
    for (int i = 0; i < 7; i++) {
      final y = 112.0 + i * 19;

      canvas.drawLine(
        Offset(190, y),
        Offset(
          i.isEven ? 205 : 200,
          y,
        ),

        Paint()
          ..strokeWidth = 1.4
          ..color = Colors.white.withValues(
            alpha: 0.55,
          ),
      );
    }

    canvas.restore();

    // Bottle outline
    canvas.drawPath(
      bottle,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = ice.withValues(alpha: 0.85),
    );

    // Bottle cap
    final cap = RRect.fromRectAndRadius(
      const Rect.fromLTWH(
        111, 30, 78, 31,
      ),

      const Radius.circular(9),
    );

    canvas.drawRRect(
      cap,

      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFCAF0F8),
            Color(0xFF679CB8),
            Color(0xFF90E0EF),
          ],
        ).createShader(cap.outerRect),
    );

    for (int i = 0; i < 7; i++) {
      final x = 119.0 + i * 10;

      canvas.drawLine(
        Offset(x, 35),
        Offset(x, 55),

        Paint()
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(
            alpha: 0.35,
          ),
      );
    }

    // Floating record card
    _drawGlassCard(
      canvas,
      const Rect.fromLTWH(
        178, 180, 115, 57,
      ),
    );

    _drawText(
      canvas,
      'RECORD ADDED',
      const Offset(189, 190),
      8,
      ice,
    );

    _drawText(
      canvas,
      '+250 ml',
      const Offset(189, 205),
      19,
      Colors.white,
      bold: true,
    );
  }

  // ==========================================
  // PAGE 2: CLOCK AND WEEKLY CHART
  // ==========================================

  void _drawReminder(Canvas canvas) {
    const center = Offset(150, 135);

    canvas.drawCircle(
      center,
      81,

      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            Color(0xFF39789D),
            Color(0xFF123B63),
          ],
        ).createShader(
          Rect.fromCircle(
            center: center,
            radius: 81,
          ),
        ),
    );

    canvas.drawCircle(
      center,
      81,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = ice,
    );

    canvas.drawCircle(
      center,
      69,

      Paint()
        ..color = const Color(0xFF132F46),
    );

    // Clock markers
    for (int i = 0; i < 12; i++) {
      final angle =
          i * math.pi / 6 - math.pi / 2;

      final start = Offset(
        center.dx + math.cos(angle) * 53,
        center.dy + math.sin(angle) * 53,
      );

      final end = Offset(
        center.dx + math.cos(angle) * 62,
        center.dy + math.sin(angle) * 62,
      );

      canvas.drawLine(
        start,
        end,

        Paint()
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = ice,
      );
    }

    // Clock hands
    final handPaint = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;

    canvas.drawLine(
      center,
      const Offset(150, 92),
      handPaint,
    );

    canvas.drawLine(
      center,
      const Offset(188, 157),
      handPaint,
    );

    canvas.drawCircle(
      center,
      6,

      Paint()..color = aqua,
    );

    // Notification card
    _drawGlassCard(
      canvas,
      const Rect.fromLTWH(
        5, 28, 148, 53,
      ),
    );

    _drawIcon(
      canvas,
      Icons.notifications_active_rounded,
      const Offset(16, 43),
      23,
      ice,
    );

    _drawText(
      canvas,
      'Daily Reminder',
      const Offset(46, 39),
      12,
      Colors.white,
      bold: true,
    );

    _drawText(
      canvas,
      '3:30 PM',
      const Offset(46, 56),
      10,
      ice,
    );

    // Statistics card
    _drawGlassCard(
      canvas,
      const Rect.fromLTWH(
        137, 205, 155, 76,
      ),
    );

    _drawText(
      canvas,
      'WEEKLY RECORDS',
      const Offset(149, 216),
      9,
      ice,
    );

    const heights = [
      17.0,
      29.0,
      23.0,
      35.0,
      26.0,
      40.0,
      20.0,
    ];

    for (int i = 0; i < heights.length; i++) {
      final x = 150.0 + i * 19;

      final h = heights[i];

      final bar = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          x,
          270 - h,
          11,
          h,
        ),

        const Radius.circular(3),
      );

      canvas.drawRRect(
        bar,

        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,

            colors: [
              Color(0xFF90E0EF),
              Color(0xFF0096C7),
            ],
          ).createShader(bar.outerRect),
      );
    }
  }

  // ==========================================
  // PAGE 3: MAKE IT YOURS
  // ==========================================

  void _drawPersonalisation(Canvas canvas) {
    // Phone frame
    final phone = RRect.fromRectAndRadius(
      const Rect.fromLTWH(
        79, 15, 143, 267,
      ),

      const Radius.circular(27),
    );

    canvas.drawRRect(
      phone,

      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            Color(0xFF39789D),
            Color(0xFF0C2035),
            Color(0xFF254F69),
          ],
        ).createShader(phone.outerRect),
    );

    canvas.drawRRect(
      phone,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ice,
    );

    // Screen
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(
          88, 25, 125, 247,
        ),

        const Radius.circular(20),
      ),

      Paint()
        ..color = const Color(0xFF132F46),
    );

    // Phone speaker
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(
          133, 31, 35, 5,
        ),

        const Radius.circular(3),
      ),

      Paint()
        ..color = ice.withValues(alpha: 0.4),
    );

    // Profile icon
    canvas.drawCircle(
      const Offset(150, 72),
      25,

      Paint()
        ..shader = const LinearGradient(
          colors: [
            aqua,
            blue,
          ],
        ).createShader(
          const Rect.fromLTWH(
            125, 47, 50, 50,
          ),
        ),
    );

    _drawIcon(
      canvas,
      Icons.person_rounded,
      const Offset(133, 54),
      34,
      Colors.white,
    );

    _drawText(
      canvas,
      'MY PROFILE',
      const Offset(115, 106),
      10,
      ice,
      bold: true,
    );

    // Theme and preferences
    _drawPreference(
      canvas,
      128,
      'Dark Mode',
      Icons.dark_mode_rounded,
      true,
    );

    _drawPreference(
      canvas,
      166,
      'Animation',
      Icons.waves_rounded,
      true,
    );

    _drawPreference(
      canvas,
      204,
      'PIN Lock',
      Icons.lock_outline_rounded,
      false,
    );

    // Floating theme icon
    _drawGlassCard(
      canvas,
      const Rect.fromLTWH(
        8, 65, 65, 70,
      ),
    );

    _drawIcon(
      canvas,
      Icons.palette_rounded,
      const Offset(24, 76),
      33,
      ice,
    );

    _drawText(
      canvas,
      'THEME',
      const Offset(20, 114),
      10,
      Colors.white,
      bold: true,
    );

    // Floating fingerprint badge
    canvas.drawCircle(
      const Offset(230, 230),
      40,

      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            Color(0xFF48CAE4),
            Color(0xFF0077B6),
            Color(0xFF123B63),
          ],
        ).createShader(
          const Rect.fromLTWH(
            190, 190, 80, 80,
          ),
        ),
    );

    canvas.drawCircle(
      const Offset(230, 230),
      40,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ice,
    );

    _drawIcon(
      canvas,
      Icons.fingerprint_rounded,
      const Offset(204, 204),
      52,
      Colors.white,
    );
  }

  // ==========================================
  // SETTINGS CARD ILLUSTRATION
  // ==========================================

  void _drawPreference(
      Canvas canvas,
      double y,
      String label,
      IconData icon,
      bool enabled,
      ) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        98, y, 105, 29,
      ),

      const Radius.circular(7),
    );

    canvas.drawRRect(
      rect,

      Paint()
        ..color = const Color(0xFF254F69),
    );

    _drawIcon(
      canvas,
      icon,
      Offset(104, y + 7),
      15,
      ice,
    );

    _drawText(
      canvas,
      label,
      Offset(124, y + 9),
      9,
      Colors.white,
    );

    // Switch illustration
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          176, y + 9, 21, 11,
        ),

        const Radius.circular(6),
      ),

      Paint()
        ..color = enabled
            ? blue
            : const Color(0xFF64788A),
    );

    canvas.drawCircle(
      Offset(
        enabled ? 191 : 182,
        y + 14.5,
      ),

      4,

      Paint()..color = ice,
    );
  }

  // ==========================================
  // REUSABLE GLASS CARD
  // ==========================================

  void _drawGlassCard(
      Canvas canvas,
      Rect rect,
      ) {
    final card = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(12),
    );

    canvas.drawRRect(
      card,

      Paint()
        ..color = Colors.black.withValues(
          alpha: 0.25,
        )

        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          8,
        ),
    );

    canvas.drawRRect(
      card,

      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            Color(0xF0254F69),
            Color(0xEE123B63),
          ],
        ).createShader(rect),
    );

    canvas.drawRRect(
      card,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ice.withValues(alpha: 0.60),
    );
  }

  // ==========================================
  // DRAW TEXT
  // ==========================================

  void _drawText(
      Canvas canvas,
      String text,
      Offset position,
      double fontSize,
      Color color, {
        bool bold = false,
      }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,

        style: TextStyle(
          fontSize: fontSize,

          color: color,

          fontWeight: bold
              ? FontWeight.bold
              : FontWeight.w500,
        ),
      ),

      textDirection: TextDirection.ltr,
    );

    painter.layout();

    painter.paint(
      canvas,
      position,
    );

    painter.dispose();
  }

  // ==========================================
  // DRAW MATERIAL ICON
  // ==========================================

  void _drawIcon(
      Canvas canvas,
      IconData icon,
      Offset position,
      double size,
      Color color,
      ) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(
          icon.codePoint,
        ),

        style: TextStyle(
          fontFamily: icon.fontFamily,

          package: icon.fontPackage,

          fontSize: size,

          color: color,
        ),
      ),

      textDirection: TextDirection.ltr,
    );

    painter.layout();

    painter.paint(
      canvas,
      position,
    );

    painter.dispose();
  }

  @override
  bool shouldRepaint(
      covariant _OceanIllustrationPainter oldDelegate,
      ) {
    return oldDelegate.animation != animation ||
        oldDelegate.illustration != illustration;
  }
}
