import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../core/theme.dart';

class CourseCompletionCelebration extends StatefulWidget {
  final String courseTitle;
  final VoidCallback onViewCertificate;
  final VoidCallback onShare;
  final VoidCallback onContinue;

  const CourseCompletionCelebration({
    super.key,
    required this.courseTitle,
    required this.onViewCertificate,
    required this.onShare,
    required this.onContinue,
  });

  @override
  State<CourseCompletionCelebration> createState() =>
      _CourseCompletionCelebrationState();
}

class _CourseCompletionCelebrationState
    extends State<CourseCompletionCelebration> with TickerProviderStateMixin {
  late AnimationController _confettiController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _scaleController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Confetti animation
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _confettiController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: ConfettiPainter(_confettiController.value),
                    size: Size.infinite,
                  );
                },
              ),
            ),
            // Main content
            SlideTransition(
              position: _slideAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF4338CA),
                        Color(0xFF6D28D9),
                        Color(0xFF8B5CF6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: kPrimary.withOpacity(0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated trophy/badge
                      _buildAnimatedBadge(),
                      const SizedBox(height: 24),

                      // Title
                      const Text(
                        '🎉 Course Completed!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Course name
                      Text(
                        widget.courseTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Certificate earned badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: Colors.amber.withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.workspace_premium,
                                color: Colors.amber, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Certificate Earned',
                              style: TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Stats row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildStat('10', 'Lessons'),
                          Container(
                            width: 1,
                            height: 40,
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            color: Colors.white24,
                          ),
                          _buildStat('100%', 'Score'),
                          Container(
                            width: 1,
                            height: 40,
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            color: Colors.white24,
                          ),
                          _buildStat('500', 'XP Earned'),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Action buttons
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: widget.onViewCertificate,
                          icon: const Icon(Icons.workspace_premium),
                          label: const Text('View Certificate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: widget.onShare,
                              icon: const Icon(Icons.share),
                              label: const Text('Share'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white30),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: widget.onContinue,
                              icon: const Icon(Icons.arrow_forward),
                              label: const Text('Continue'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white30),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedBadge() {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.elasticOut,
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Colors.amber, Colors.orange],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.emoji_events,
              size: 50,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

// Confetti painter for celebration effect
class ConfettiPainter extends CustomPainter {
  final double progress;
  final List<ConfettiParticle> particles;

  ConfettiPainter(this.progress)
      : particles = List.generate(50, (index) => ConfettiParticle());

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      particle.update(progress);
      particle.draw(canvas, size);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ConfettiParticle {
  double x = 0;
  double y = 0;
  double size = 0;
  double speed = 0;
  double angle = 0;
  Color color = Colors.red;
  double rotation = 0;
  double rotationSpeed = 0;

  ConfettiParticle() {
    reset();
  }

  void reset() {
    x = math.Random().nextDouble();
    y = -0.1 - math.Random().nextDouble() * 0.2;
    size = 5 + math.Random().nextDouble() * 10;
    speed = 0.3 + math.Random().nextDouble() * 0.4;
    angle = math.Random().nextDouble() * math.pi * 2;
    rotation = math.Random().nextDouble() * math.pi * 2;
    rotationSpeed = (math.Random().nextDouble() - 0.5) * 0.2;

    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
      Colors.pink,
      Colors.cyan,
    ];
    color = colors[math.Random().nextInt(colors.length)];
  }

  void update(double progress) {
    y += speed * 0.01;
    x += math.sin(angle) * 0.002;
    rotation += rotationSpeed;

    if (y > 1.2) {
      reset();
      y = -0.1;
    }
  }

  void draw(Canvas canvas, Size canvasSize) {
    final paint = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final particleSizeValue = size.toDouble();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(x * canvasSize.width, y * canvasSize.height),
        width: particleSizeValue,
        height: particleSizeValue * 0.6,
      ),
      Radius.circular(particleSizeValue * 0.1),
    );

    canvas.save();
    canvas.translate(x * canvasSize.width, y * canvasSize.height);
    canvas.rotate(rotation);
    canvas.translate(-x * canvasSize.width, -y * canvasSize.height);
    canvas.drawRRect(rect, paint);
    canvas.restore();
  }
}

// Helper function to show the celebration
void showCourseCompletionDialog(
  BuildContext context,
  String courseTitle, {
  required VoidCallback onViewCertificate,
  required VoidCallback onShare,
  required VoidCallback onContinue,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black87,
    builder: (context) => CourseCompletionCelebration(
      courseTitle: courseTitle,
      onViewCertificate: onViewCertificate,
      onShare: onShare,
      onContinue: onContinue,
    ),
  );
}
