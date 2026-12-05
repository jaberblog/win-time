import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const FlipClockApp());
}

class FlipClockApp extends StatelessWidget {
  const FlipClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jaber.khdai Flip Clock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF141417),
      ),
      home: const FlipClockScreen(),
    );
  }
}

class FlipClockScreen extends StatefulWidget {
  const FlipClockScreen({super.key});

  @override
  State<FlipClockScreen> createState() => _FlipClockScreenState();
}

class _FlipClockScreenState extends State<FlipClockScreen>
    with SingleTickerProviderStateMixin {
  late Timer _clockTimer;
  late DateTime _now;
  late AnimationController _sheenController;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final current = DateTime.now();
      if (current.second != _now.second) {
        setState(() {
          _now = current;
        });
      }
    });

    _sheenController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _sheenController.dispose();
    super.dispose();
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    // ساعت سیستم: HH : mm : ss (مثلا 03:00:56)
    final hourStr = _twoDigits(_now.hour);
    final minStr = _twoDigits(_now.minute);
    final secStr = _twoDigits(_now.second);

    // تاریخ سیستم: DD : MM : YY (مثلا 05:12:23)
    final dayStr = _twoDigits(_now.day);
    final monthStr = _twoDigits(_now.month);
    final yearStr = _twoDigits(_now.year % 100);

    return Scaffold(
      backgroundColor: const Color(0xFF141417),
      body: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 1900,
            height: 1100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 48),
                // Group 9: Instagram Logo + Jaber.khdai
                _buildHeader(),
                const SizedBox(height: 120),
                // Group 10: Clock Row (HH : mm : ss)
                _buildTileRow(
                  d1: hourStr[0],
                  d2: hourStr[1],
                  d3: minStr[0],
                  d4: minStr[1],
                  d5: secStr[0],
                  d6: secStr[1],
                  separator: ':',
                ),
                const SizedBox(height: 60),
                // Group 11: Date Row (DD : MM : YY)
                _buildTileRow(
                  d1: dayStr[0],
                  d2: dayStr[1],
                  d3: monthStr[0],
                  d4: monthStr[1],
                  d5: yearStr[0],
                  d6: yearStr[1],
                  separator: ':',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    const String instagramSvg = '''
<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M24 4.32187C30.4125 4.32187 31.1719 4.35 33.6938 4.4625C36.0375 4.56562 37.3031 4.95938 38.1469 5.2875C39.2625 5.71875 40.0688 6.24375 40.9031 7.07812C41.7469 7.92188 42.2625 8.71875 42.6938 9.83438C43.0219 10.6781 43.4156 11.9531 43.5188 14.2875C43.6313 16.8187 43.6594 17.5781 43.6594 23.9813C43.6594 30.3938 43.6313 31.1531 43.5188 33.675C43.4156 36.0188 43.0219 37.2844 42.6938 38.1281C42.2625 39.2438 41.7375 40.05 40.9031 40.8844C40.0594 41.7281 39.2625 42.2438 38.1469 42.675C37.3031 43.0031 36.0281 43.3969 33.6938 43.5C31.1625 43.6125 30.4031 43.6406 24 43.6406C17.5875 43.6406 16.8281 43.6125 14.3063 43.5C11.9625 43.3969 10.6969 43.0031 9.85313 42.675C8.7375 42.2438 7.93125 41.7188 7.09688 40.8844C6.25313 40.0406 5.7375 39.2438 5.30625 38.1281C4.97813 37.2844 4.58438 36.0094 4.48125 33.675C4.36875 31.1438 4.34063 30.3844 4.34063 23.9813C4.34063 17.5688 4.36875 16.8094 4.48125 14.2875C4.58438 11.9437 4.97813 10.6781 5.30625 9.83438C5.7375 8.71875 6.2625 7.9125 7.09688 7.07812C7.94063 6.23438 8.7375 5.71875 9.85313 5.2875C10.6969 4.95938 11.9719 4.56562 14.3063 4.4625C16.8281 4.35 17.5875 4.32187 24 4.32187ZM24 0C17.4844 0 16.6688 0.028125 14.1094 0.140625C11.5594 0.253125 9.80625 0.665625 8.2875 1.25625C6.70312 1.875 5.3625 2.69062 4.03125 4.03125C2.69063 5.3625 1.875 6.70313 1.25625 8.27813C0.665625 9.80625 0.253125 11.55 0.140625 14.1C0.028125 16.6687 0 17.4844 0 24C0 30.5156 0.028125 31.3312 0.140625 33.8906C0.253125 36.4406 0.665625 38.1938 1.25625 39.7125C1.875 41.2969 2.69063 42.6375 4.03125 43.9688C5.3625 45.3 6.70313 46.125 8.27813 46.7344C9.80625 47.325 11.55 47.7375 14.1 47.85C16.6594 47.9625 17.475 47.9906 23.9906 47.9906C30.5063 47.9906 31.3219 47.9625 33.8813 47.85C36.4313 47.7375 38.1844 47.325 39.7031 46.7344C41.2781 46.125 42.6188 45.3 43.95 43.9688C45.2812 42.6375 46.1063 41.2969 46.7156 39.7219C47.3063 38.1938 47.7188 36.45 47.8313 33.9C47.9438 31.3406 47.9719 30.525 47.9719 24.0094C47.9719 17.4938 47.9438 16.6781 47.8313 14.1188C47.7188 11.5688 47.3063 9.81563 46.7156 8.29688C46.125 6.70312 45.3094 5.3625 43.9688 4.03125C42.6375 2.7 41.2969 1.875 39.7219 1.26562C38.1938 0.675 36.45 0.2625 33.9 0.15C31.3313 0.028125 30.5156 0 24 0Z" fill="white" fill-opacity="0.6"/>
<path d="M24 11.6719C17.1938 11.6719 11.6719 17.1938 11.6719 24C11.6719 30.8062 17.1938 36.3281 24 36.3281C30.8062 36.3281 36.3281 30.8062 36.3281 24C36.3281 17.1938 30.8062 11.6719 24 11.6719ZM24 31.9969C19.5844 31.9969 16.0031 28.4156 16.0031 24C16.0031 19.5844 19.5844 16.0031 24 16.0031C28.4156 16.0031 31.9969 19.5844 31.9969 24C31.9969 28.4156 28.4156 31.9969 24 31.9969Z" fill="white" fill-opacity="0.6"/>
<path d="M39.6937 11.1848C39.6937 12.7785 38.4 14.0629 36.8156 14.0629C35.2219 14.0629 33.9375 12.7691 33.9375 11.1848C33.9375 9.59102 35.2313 8.30664 36.8156 8.30664C38.4 8.30664 39.6937 9.60039 39.6937 11.1848Z" fill="white" fill-opacity="0.6"/>
</svg>
''';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withOpacity(0.18),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: AnimatedBuilder(
              animation: _sheenController,
              builder: (context, child) {
                return ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) {
                    final double slide = _sheenController.value * 3.0 - 1.0;
                    return LinearGradient(
                      begin: Alignment(slide - 0.5, -1.0),
                      end: Alignment(slide + 0.5, 1.0),
                      colors: [
                        Colors.white.withOpacity(0.6),
                        const Color(0xFFFEDA75),
                        const Color(0xFFFA7E1E),
                        const Color(0xFFD62976),
                        const Color(0xFF962FBF),
                        Colors.white.withOpacity(0.6),
                      ],
                      stops: const [0.0, 0.25, 0.45, 0.65, 0.85, 1.0],
                    ).createShader(bounds);
                  },
                  child: child,
                );
              },
              child: SvgPicture.string(
                instagramSvg,
                width: 48,
                height: 48,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Jaber.khdai',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.95),
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildTileRow({
    required String d1,
    required String d2,
    required String d3,
    required String d4,
    required String d5,
    required String d6,
    required String separator,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FlipDigitTile(digit: d1),
        const SizedBox(width: 16),
        FlipDigitTile(digit: d2),
        _buildSeparator(separator),
        FlipDigitTile(digit: d3),
        const SizedBox(width: 16),
        FlipDigitTile(digit: d4),
        _buildSeparator(separator),
        FlipDigitTile(digit: d5),
        const SizedBox(width: 16),
        FlipDigitTile(digit: d6),
      ],
    );
  }

  Widget _buildSeparator(String char) {
    return SizedBox(
      width: 58,
      height: 300,
      child: Center(
        child: Text(
          char,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 100,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.95),
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

class FlipDigitTile extends StatefulWidget {
  final String digit;

  const FlipDigitTile({
    super.key,
    required this.digit,
  });

  @override
  State<FlipDigitTile> createState() => _FlipDigitTileState();
}

class _FlipDigitTileState extends State<FlipDigitTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late String _currentDigit;
  late String _previousDigit;

  @override
  void initState() {
    super.initState();
    _currentDigit = widget.digit;
    _previousDigit = widget.digit;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutQuad,
    );
  }

  @override
  void didUpdateWidget(covariant FlipDigitTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.digit != oldWidget.digit) {
      _previousDigit = oldWidget.digit;
      _currentDigit = widget.digit;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(46),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1E1E22),
            Color(0xFF0E0E10),
            Color(0xFF050506),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        border: Border.all(
          color: const Color(0xFF383840),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 40,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Recess frame (x: 13, y: 13, 184x274)
          Positioned(
            left: 13,
            top: 13,
            width: 184,
            height: 274,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF050506),
                borderRadius: BorderRadius.circular(34),
              ),
              child: Center(
                // Inner Card (164x254)
                child: SizedBox(
                  width: 164,
                  height: 254,
                  child: AnimatedBuilder(
                    animation: _animation,
                    builder: (context, _) {
                      final double value = _animation.value;
                      final bool isFirstHalf = value < 0.5;
                      return Stack(
                        children: [
                          // 1. Static Top Half (shows new digit)
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 127,
                            child: _buildCardHalf(
                              digit: _currentDigit,
                              isTop: true,
                              shadeOpacity: 0.0,
                            ),
                          ),
                          // 2. Static Bottom Half (shows previous digit during flip, then new)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            height: 127,
                            child: _buildCardHalf(
                              digit: _controller.isAnimating
                                  ? _previousDigit
                                  : _currentDigit,
                              isTop: false,
                              shadeOpacity: _controller.isAnimating && !isFirstHalf
                                  ? (1.0 - value) * 0.7
                                  : 0.0,
                            ),
                          ),
                          // 3. Animated Flipping Flap
                          if (_controller.isAnimating)
                            isFirstHalf
                                ? Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    height: 127,
                                    child: Transform(
                                      alignment: Alignment.bottomCenter,
                                      transform: Matrix4.identity()
                                        ..setEntry(3, 2, 0.0025)
                                        ..rotateX(value * math.pi),
                                      child: _buildCardHalf(
                                        digit: _previousDigit,
                                        isTop: true,
                                        shadeOpacity: value * 0.8,
                                      ),
                                    ),
                                  )
                                : Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    height: 127,
                                    child: Transform(
                                      alignment: Alignment.topCenter,
                                      transform: Matrix4.identity()
                                        ..setEntry(3, 2, 0.0025)
                                        ..rotateX((1.0 - value) * -math.pi),
                                      child: _buildCardHalf(
                                        digit: _currentDigit,
                                        isTop: false,
                                        shadeOpacity: (1.0 - value) * 0.8,
                                      ),
                                    ),
                                  ),
                          // Middle Seam (y: 126, height: 3)
                          Positioned(
                            top: 125.5,
                            left: 0,
                            right: 0,
                            child: Column(
                              children: [
                                Container(
                                  height: 3,
                                  color: const Color(0xFF050506),
                                ),
                                Container(
                                  height: 1,
                                  color: Colors.white.withOpacity(0.07),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          // Left Metallic Pin
          Positioned(
            left: 14,
            top: 128,
            width: 8,
            height: 44,
            child: _buildPin(),
          ),
          // Right Metallic Pin
          Positioned(
            left: 188,
            top: 128,
            width: 8,
            height: 44,
            child: _buildPin(),
          ),
        ],
      ),
    );
  }

  Widget _buildPin() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4.5),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF5E626B),
            Color(0xFFE9ECF2),
            Color(0xFF9CA1AB),
            Color(0xFF4C5058),
          ],
          stops: [0.0, 0.35, 0.60, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHalf({
    required String digit,
    required bool isTop,
    required double shadeOpacity,
  }) {
    final BorderRadius borderRadius = isTop
        ? const BorderRadius.vertical(top: Radius.circular(26))
        : const BorderRadius.vertical(bottom: Radius.circular(26));

    final List<Color> bgColors = isTop
        ? [const Color(0xFF34353C), const Color(0xFF2C2D33)]
        : [const Color(0xFF26272C), const Color(0xFF202125)];

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: 164,
        height: 127,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: bgColors,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              top: isTop ? 0 : -127,
              left: 0,
              width: 164,
              height: 254,
              child: Center(
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFD8DAE2),
                      Color(0xFFB4B7C2),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    digit,
                    style: GoogleFonts.ibmPlexMono(
                      fontSize: 150,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
            if (shadeOpacity > 0)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(shadeOpacity.clamp(0.0, 1.0)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
