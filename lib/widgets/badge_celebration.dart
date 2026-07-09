import 'dart:math';
import 'package:flutter/material.dart';

class BadgeCelebration extends StatefulWidget {
  final String badgeName;
  final VoidCallback onDismiss;

  const BadgeCelebration({
    super.key,
    required this.badgeName,
    required this.onDismiss,
  });

  @override
  State<BadgeCelebration> createState() => _BadgeCelebrationState();
}

class _BadgeCelebrationState extends State<BadgeCelebration> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _scaleAnim = CurvedAnimation(parent: _animController, curve: Curves.elasticOut);
    _fadeAnim = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _animController, curve: const Interval(0.6, 1, curve: Curves.easeOut)),
    );
    _animController.forward();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.amber.shade700, Colors.orange.shade800]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 2)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Transform.rotate(
                      angle: sin(i * 0.5) * 0.2,
                      child: Icon(Icons.star, color: Colors.white, size: 24 + (i * 4).toDouble()),
                    ),
                  )),
                ),
                const SizedBox(height: 12),
                Icon(Icons.military_tech, size: 56, color: Colors.white),
                const SizedBox(height: 12),
                Text('Badge Earned!', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white70)),
                const SizedBox(height: 4),
                Text(widget.badgeName, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}