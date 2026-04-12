import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class RankBadge extends StatelessWidget {
  final UserProfile profile;
  final double size;

  const RankBadge({super.key, required this.profile, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final color = profile.color;
    final label = profile.isMaxLevel ? 'MAX' : '${profile.level}';
    final fontSize = profile.level >= 100 ? size * 0.28 : size * 0.36;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.18), Colors.transparent],
          radius: 0.9,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'LVL',
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: size * 0.14,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              height: 1,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
