import 'package:flutter/material.dart';
import 'package:healora/utils/theme.dart';

class HeartWithECG extends StatefulWidget {
  final double size;
  final Color heartColor;
  final Color ecgColor;

  const HeartWithECG({
    super.key,
    required this.size,
    this.heartColor = const Color(0xFFE53935),
    this.ecgColor = Colors.white,
  });

  @override
  State<HeartWithECG> createState() => _HeartWithECGState();
}

class _HeartWithECGState extends State<HeartWithECG> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heartbeatAnimation;
  late Animation<double> _ecgAnimation;

  @override
  void initState() {
    super.initState();
    // Increased duration for slower animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _heartbeatAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.1), weight: 15), // Reduced scale for subtler heartbeat
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 0.95), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.05), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0),
      ),
    );

    _ecgAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0),
      ),
    );

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _heartbeatAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _heartbeatAnimation.value,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Solid heart background
                Icon(
                  Icons.favorite,
                  color: widget.heartColor,
                  size: widget.size,
                ),
                
                // ECG line drawn inside the heart
                ClipPath(
                  clipper: HeartClipper(),
                  child: SizedBox(
                    width: widget.size * 0.9, // Increased width to reach edges
                    height: widget.size * 0.7, // Adjusted height
                    child: CustomPaint(
                      painter: ECGLinePainter(
                        animation: _controller,
                        color: widget.ecgColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HeartClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final width = size.width;
    final height = size.height;
    
    // Heart shape path for clipping
    path.moveTo(width / 2, height * 0.25);
    
    // Left curve
    path.cubicTo(
      width * 0.2, height * 0.1, 
      width * 0.1, height * 0.4, 
      width / 2, height * 0.8
    );
    
    // Right curve
    path.cubicTo(
      width * 0.9, height * 0.4, 
      width * 0.8, height * 0.1, 
      width / 2, height * 0.25
    );
    
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class ECGLinePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  ECGLinePainter({
    required this.animation,
    required this.color,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final width = size.width;
    final height = size.height;
    
    final path = Path();
    
    // Calculate animation progress
    final animValue = animation.value;
    
    // Start at the left edge
    path.moveTo(0, height / 2);
    
    // Draw horizontal ECG line with heartbeat pattern
    final lineSegments = 12.0;  // Reduced to increase wavelength
    final segmentWidth = width / lineSegments;
    double currentX = 0;
    
    for (int i = 0; i < lineSegments; i++) {
      double progress = i / lineSegments;
      
      // Calculate how far through the animation we are (slower movement)
      double beatPosition = (animValue * 0.5) % 1.0;
      
      // Draw spikes for the heartbeat section - only one complete heartbeat
      if (progress > beatPosition - 0.15 && progress < beatPosition) {
        // First small bump up
        path.lineTo(currentX + segmentWidth * 0.2, height * 0.45);
        
        // Back down and negative dip
        path.lineTo(currentX + segmentWidth * 0.4, height * 0.55);
        
        // Big spike up
        path.lineTo(currentX + segmentWidth * 0.6, height * 0.3);
        
        // Down to below baseline
        path.lineTo(currentX + segmentWidth * 0.8, height * 0.65);
        
        // Return to baseline
        path.lineTo(currentX + segmentWidth, height / 2);
        
        // Move past this section
        currentX += segmentWidth;
      } else {
        // Normal baseline
        path.lineTo(currentX + segmentWidth, height / 2);
        currentX += segmentWidth;
      }
    }
    
    // Ensure the line reaches the right edge
    if (currentX < width) {
      path.lineTo(width, height / 2);
    }
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
