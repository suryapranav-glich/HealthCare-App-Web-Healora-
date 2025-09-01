import 'package:flutter/material.dart';
import 'dart:math' as math;

class HeartWithRate extends StatefulWidget {
  final double size;
  final Color heartColor;
  final Color rateColor;
  final int pulseRate;

  const HeartWithRate({
    super.key,
    required this.size,
    this.heartColor = const Color(0xFFE53935),
    this.rateColor = Colors.white,
    this.pulseRate = 75,
  });

  @override
  State<HeartWithRate> createState() => _HeartWithRateState();
}

class _HeartWithRateState extends State<HeartWithRate> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heartbeatAnimation;
  late int _displayedRate;
  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _heartbeatAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 0.85), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.15), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0),
      ),
    );

    _displayedRate = widget.pulseRate;
    _controller.repeat();
    
    // Slightly vary the pulse rate for realism
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          // Vary the pulse rate by ±3 BPM for a more realistic effect
          _displayedRate = widget.pulseRate + _random.nextInt(7) - 3;
        });
      }
    });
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
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Heart icon
              Icon(
                Icons.favorite,
                color: widget.heartColor,
                size: widget.size,
              ),
              
              // Pulse rate text
              Text(
                '$_displayedRate',
                style: TextStyle(
                  color: widget.rateColor,
                  fontWeight: FontWeight.bold,
                  fontSize: widget.size * 0.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
