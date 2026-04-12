import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class XpBar extends StatelessWidget {
  final UserProfile profile;

  const XpBar({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final color = profile.color;
    final isMax = profile.isMaxLevel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${profile.totalXp} XP',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              isMax
                  ? 'MAX LEVEL'
                  : '${profile.xpToNextLevel} XP to Level ${profile.level + 1}',
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: profile.levelProgress,
            minHeight: 8,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
