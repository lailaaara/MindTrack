import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CurvedArcTimer extends StatefulWidget {
  final double progress; // 0.0 to 1.0 (1.0 = full 360 circle countdown, decreases to 0)
  final String timeString; // e.g. "25:00", "13:15"
  final double size;
  final bool isRunning;

  const CurvedArcTimer({
    super.key,
    required this.progress,
    required this.timeString,
    this.size = 260,
    this.isRunning = false,
  });

  @override
  State<CurvedArcTimer> createState() => _CurvedArcTimerState();
}

class _CurvedArcTimerState extends State<CurvedArcTimer> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Continuous Orbiting Animation (Lingkaran berputar memutari hourglass)
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    // 2. Subtle Breathing Pulse Animation for Ambient Glow
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    if (widget.isRunning) {
      _rotationController.repeat();
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant CurvedArcTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning != oldWidget.isRunning) {
      if (widget.isRunning) {
        _rotationController.repeat();
        _pulseController.repeat(reverse: true);
      } else {
        _rotationController.stop();
        _pulseController.stop();
        _pulseController.animateTo(0.0);
      }
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final isDark = AppColors.isDark;
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _pulseAnimation]),
      builder: (context, child) {
        final rotationAngle = _rotationController.value * 2 * math.pi;
        final pulse = _pulseAnimation.value;

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 1. Smooth Animated Countdown Orbit & Revolving Particle Ring
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: widget.progress.clamp(0.0, 1.0)),
                duration: Duration(milliseconds: widget.isRunning ? 980 : 350),
                curve: widget.isRunning ? Curves.linear : Curves.easeOutCubic,
                builder: (context, animatedProgress, child) {
                  return CustomPaint(
                    size: Size(widget.size, widget.size),
                    painter: _HourglassOrbitPainter(
                      progress: animatedProgress,
                      rotationAngle: rotationAngle,
                      pulse: widget.isRunning ? pulse : 0.0,
                      isRunning: widget.isRunning,
                      isDark: isDark,
                    ),
                  );
                },
              ),

              // 2. Digital Countdown Time positioned clearly below the Hourglass
              Positioned(
                bottom: widget.size * 0.11,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isDark ? const Color(0xFF0D1E17) : Colors.white).withAlpha(210),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: widget.isRunning
                          ? AppColors.accentMintText.withAlpha(110)
                          : AppColors.border.withAlpha(140),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(isDark ? 100 : 18),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.timeString,
                    style: TextStyle(
                      fontSize: widget.size * 0.10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: AppColors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      shadows: [
                        if (isDark)
                          Shadow(
                            color: Colors.black.withAlpha(160),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        if (widget.isRunning)
                          Shadow(
                            color: AppColors.accentMintText.withAlpha(80),
                            blurRadius: 10,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HourglassOrbitPainter extends CustomPainter {
  final double progress;
  final double rotationAngle;
  final double pulse;
  final bool isRunning;
  final bool isDark;

  _HourglassOrbitPainter({
    required this.progress,
    required this.rotationAngle,
    required this.pulse,
    required this.isRunning,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = (size.width / 2) - 8;
    final trackRadius = outerRadius - 4;

    // Start angle at 12 o'clock: -90 degrees (-pi / 2)
    const startAngle = -math.pi / 2;
    const fullCircle = 2 * math.pi;

    // ==========================================
    // 1. Ambient Center Atmosphere Glow
    // ==========================================
    final ambientPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          isRunning
              ? AppColors.accentMint.withAlpha((18 + (14 * pulse)).toInt())
              : AppColors.surfaceLight.withAlpha(35),
          Colors.transparent,
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: trackRadius));

    canvas.drawCircle(center, trackRadius, ambientPaint);

    // ==========================================
    // 2. Base Orbital Ring Track (Enclosing the Hourglass)
    // ==========================================
    final baseTrackPaint = Paint()
      ..color = isDark ? const Color(0xFF162D24) : const Color(0xFFE0ECE6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    canvas.drawCircle(center, trackRadius, baseTrackPaint);

    // Thin outer boundary hairline
    final hairlinePaint = Paint()
      ..color = AppColors.border.withAlpha(110)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, outerRadius, hairlinePaint);

    // ==========================================
    // 3. Countdown Progress Arc (1.0 = Full Circle, shrinks to 0)
    // ==========================================
    if (progress > 0.003) {
      final sweepAngle = fullCircle * progress;
      final arcRect = Rect.fromCircle(center: center, radius: trackRadius);

      // Layer A: Ambient Glow Aura behind progress
      final glowPaint = Paint()
        ..color = AppColors.accentCoral.withAlpha((55 + (25 * pulse)).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.0 + (3 * pulse)
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + (3 * pulse));
      canvas.drawArc(arcRect, startAngle, sweepAngle, false, glowPaint);

      // Layer B: Vibrant Coral Orange Gradient Track
      final progressGradient = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + fullCircle,
        colors: const [
          AppColors.accentCoral,
          AppColors.accentCoralDark,
          AppColors.accentGolden,
          AppColors.accentCoral,
        ],
      );

      final progressPaint = Paint()
        ..shader = progressGradient.createShader(arcRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(arcRect, startAngle, sweepAngle, false, progressPaint);
    }

    // ==========================================
    // 4. Animated Orbiting Ring / Particle (Bergerak Memutari Hourglass)
    // ==========================================
    if (isRunning) {
      // A glowing orbital comet particle that continuously revolves 360 around the track
      final cometAngle = startAngle + rotationAngle;
      const tailAngle = 0.55; // ~32 degrees fading tail behind the comet

      final tailRect = Rect.fromCircle(center: center, radius: trackRadius);
      final tailPaint = Paint()
        ..shader = SweepGradient(
          startAngle: cometAngle - tailAngle,
          endAngle: cometAngle,
          colors: [
            Colors.transparent,
            AppColors.accentMint.withAlpha(70),
            AppColors.accentMint.withAlpha(220),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(tailRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(tailRect, cometAngle - tailAngle, tailAngle, false, tailPaint);

      // Leading Orbit Bead (Glow + White Head)
      final headX = center.dx + trackRadius * math.cos(cometAngle);
      final headY = center.dy + trackRadius * math.sin(cometAngle);
      final headCenter = Offset(headX, headY);

      // Radial Glow Halo
      final auraPaint = Paint()
        ..color = AppColors.accentMint.withAlpha((140 + (50 * pulse)).toInt())
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 7);
      canvas.drawCircle(headCenter, 9 + (2 * pulse), auraPaint);

      // Bright White Center
      final headPaint = Paint()..color = Colors.white;
      canvas.drawCircle(headCenter, 4.5, headPaint);

      // Mint Outer Ring
      final headRingPaint = Paint()
        ..color = AppColors.accentMint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(headCenter, 4.5, headRingPaint);
    } else {
      // When idle or paused, a subtle marker indicates readiness at the countdown position
      final markerAngle = startAngle + (fullCircle * progress);
      final mx = center.dx + trackRadius * math.cos(markerAngle);
      final my = center.dy + trackRadius * math.sin(markerAngle);
      final mCenter = Offset(mx, my);

      final markerAura = Paint()
        ..color = AppColors.accentCoral.withAlpha(90)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(mCenter, 7, markerAura);

      final markerFill = Paint()..color = Colors.white;
      canvas.drawCircle(mCenter, 4, markerFill);
    }

    // ==========================================
    // 5. Large Hero Hourglass (Jam Pasir Lebih Besar di Pusat)
    // ==========================================
    _drawLargeHourglass(canvas, center, pulse);
  }

  void _drawLargeHourglass(Canvas canvas, Offset center, double pulse) {
    // Hourglass positioned centered and slightly shifted up to balance digital time below
    final hCenter = Offset(center.dx, center.dy - 16);
    const double hWidth = 74.0;   // Lebar diperbesar
    const double hHeight = 112.0; // Tinggi diperbesar
    const double waistWidth = 9.0;

    final double top = hCenter.dy - (hHeight / 2);
    final double bottom = hCenter.dy + (hHeight / 2);
    final double waistY = hCenter.dy;
    final double left = hCenter.dx - (hWidth / 2);
    final double right = hCenter.dx + (hWidth / 2);

    // Symmetrical Glass Flask Path
    final glassPath = Path();
    glassPath.moveTo(left + 6, top);
    glassPath.lineTo(right - 6, top);
    // Upper right bulb curve to waist
    glassPath.cubicTo(
      right + 4, top + 24,
      hCenter.dx + waistWidth + 3, waistY - 10,
      hCenter.dx + (waistWidth / 2), waistY,
    );
    // Lower right bulb curve to base
    glassPath.cubicTo(
      hCenter.dx + waistWidth + 3, waistY + 10,
      right + 4, bottom - 24,
      right - 6, bottom,
    );
    glassPath.lineTo(left + 6, bottom);
    // Lower left bulb curve to waist
    glassPath.cubicTo(
      left - 4, bottom - 24,
      hCenter.dx - waistWidth - 3, waistY + 10,
      hCenter.dx - (waistWidth / 2), waistY,
    );
    // Upper left bulb curve to top
    glassPath.cubicTo(
      hCenter.dx - waistWidth - 3, waistY - 10,
      left - 4, top + 24,
      left + 6, top,
    );
    glassPath.close();

    // Fill semi-translucent glass interior
    final glassFillPaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF0F766E)).withAlpha(18);
    canvas.drawPath(glassPath, glassFillPaint);

    // Clip to glass interior to paint sand
    canvas.save();
    canvas.clipPath(glassPath);

    // Upper Bulb Sand (Golden Amber with smooth curved surface)
    if (progress > 0.03) {
      final sandLevel = top + (hHeight * 0.46 * (1.0 - progress)).clamp(8.0, hHeight * 0.46);
      final upperSandPath = Path();
      upperSandPath.moveTo(left - 6, bottom);
      upperSandPath.lineTo(left - 6, sandLevel);
      upperSandPath.quadraticBezierTo(
        hCenter.dx, sandLevel + 7,
        right + 6, sandLevel,
      );
      upperSandPath.lineTo(right + 6, bottom);
      upperSandPath.close();

      final upperSandGradient = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFFD97706)],
      );

      final sandPaint = Paint()
        ..shader = upperSandGradient.createShader(Rect.fromLTRB(left, top, right, bottom));
      canvas.drawPath(upperSandPath, sandPaint);
    }

    // Lower Bulb Sand Mound (Golden Amber sand collecting at base)
    final lowerSandHeight = 12.0 + (hHeight * 0.42 * (1.0 - progress)).clamp(0.0, hHeight * 0.40);
    final lowerSandTop = bottom - lowerSandHeight;

    final lowerSandPath = Path();
    lowerSandPath.moveTo(left - 6, bottom);
    lowerSandPath.lineTo(left - 6, lowerSandTop + 6);
    lowerSandPath.quadraticBezierTo(
      hCenter.dx, lowerSandTop - 6,
      right + 6, lowerSandTop + 6,
    );
    lowerSandPath.lineTo(right + 6, bottom);
    lowerSandPath.close();

    final lowerSandGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFBBF24), Color(0xFFF59E0B), Color(0xFFD97706)],
    );
    final lowerSandPaint = Paint()
      ..shader = lowerSandGradient.createShader(Rect.fromLTRB(left, top, right, bottom));
    canvas.drawPath(lowerSandPath, lowerSandPaint);

    // Active Flowing Sand Stream through the waist (with gentle pulse when running)
    if (isRunning && progress > 0.02) {
      final streamPaint = Paint()
        ..color = const Color(0xFFFBBF24).withAlpha((210 + (45 * pulse)).toInt())
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(hCenter.dx, waistY - 8),
        Offset(hCenter.dx, lowerSandTop),
        streamPaint,
      );
    }

    // Internal glass reflection sheen (left side curve)
    final sheenPath = Path();
    sheenPath.moveTo(left + 8, top + 10);
    sheenPath.cubicTo(
      left + 4, top + 28,
      hCenter.dx - waistWidth, waistY - 14,
      hCenter.dx - waistWidth + 2, waistY - 4,
    );
    final sheenPaint = Paint()
      ..color = Colors.white.withAlpha(45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(sheenPath, sheenPaint);

    canvas.restore(); // End sand clip

    // Glass Outline with Pure White / Light Sheen or Dark Forest Slate in Light Mode
    final glassOutlinePaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF1E3A30)).withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawPath(glassPath, glassOutlinePaint);

    // Top Cap & Bottom Base Plates (horizontal wooden/metallic bars)
    final platePaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF0F241D)).withAlpha(235)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.6;

    canvas.drawLine(Offset(left + 8, top), Offset(right - 8, top), platePaint);
    canvas.drawLine(Offset(left + 8, bottom), Offset(right - 8, bottom), platePaint);
  }

  @override
  bool shouldRepaint(covariant _HourglassOrbitPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.rotationAngle != rotationAngle ||
        oldDelegate.pulse != pulse ||
        oldDelegate.isRunning != isRunning ||
        oldDelegate.isDark != isDark;
  }
}
