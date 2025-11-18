import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GameIndicator extends StatelessWidget {
  final String message;
  final Color color;

  const GameIndicator({super.key, required this.message, required this.color});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        message,
        style: textTheme.titleLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    ).animate().shimmer(
      duration: 2.seconds,
      color: color.withValues(alpha: 0.3),
    );
  }
}
