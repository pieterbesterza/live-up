import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/challenge.dart';
import '../providers/user_provider.dart';

class ChallengeScreen extends StatelessWidget {
  final Challenge challenge;

  const ChallengeScreen({super.key, required this.challenge});

  Color get _categoryColor {
    switch (challenge.category) {
      case ChallengeCategory.cardio:      return const Color(0xFF29B6F6);
      case ChallengeCategory.strength:    return const Color(0xFFEF5350);
      case ChallengeCategory.flexibility: return const Color(0xFF66BB6A);
    }
  }

  String get _categoryLabel {
    switch (challenge.category) {
      case ChallengeCategory.cardio:      return 'CARDIO';
      case ChallengeCategory.strength:    return 'STRENGTH';
      case ChallengeCategory.flexibility: return 'FLEXIBILITY';
    }
  }

  IconData get _categoryIcon {
    switch (challenge.category) {
      case ChallengeCategory.cardio:      return Icons.directions_run;
      case ChallengeCategory.strength:    return Icons.fitness_center;
      case ChallengeCategory.flexibility: return Icons.self_improvement;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final completed = user.todayChallengeCompleted;
    final xpReward = user.profile!.xpRewardForLevel;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white54),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Daily Challenge',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _categoryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_categoryIcon, color: _categoryColor, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      _categoryLabel,
                      style: TextStyle(
                        color: _categoryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                challenge.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),

              // Effort badge
              Row(
                children: [
                  const Icon(Icons.timer_outlined, color: Colors.white38, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    challenge.effort,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              Container(height: 1, color: Colors.white10),
              const SizedBox(height: 28),

              const Text(
                'HOW TO DO IT',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                challenge.description,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.7,
                ),
              ),

              const Spacer(),

              // XP reward info
              if (!completed)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Complete to earn +$xpReward XP',
                      style: const TextStyle(
                        color: Color(0xFF7B61FF),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

              // Complete button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: completed
                      ? null
                      : () => _onComplete(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: completed
                        ? Colors.white12
                        : const Color(0xFF7B61FF),
                    disabledBackgroundColor: Colors.white10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: completed ? 0 : 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        completed
                            ? Icons.check_circle_outline
                            : Icons.check_circle,
                        color: completed ? Colors.white24 : Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        completed ? 'Already completed' : 'Mark as Complete',
                        style: TextStyle(
                          color: completed ? Colors.white24 : Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onComplete(BuildContext context) async {
    final provider = context.read<UserProvider>();
    final oldLevel = provider.profile!.level;

    HapticFeedback.heavyImpact();
    await provider.completeChallenge();

    if (!context.mounted) return;

    final newLevel = context.read<UserProvider>().profile!.level;
    final levelColor = context.read<UserProvider>().profile!.color;

    if (newLevel > oldLevel) {
      await _showLevelUpDialog(context, newLevel, levelColor);
      if (!context.mounted) return;
    }

    Navigator.of(context).pop();
  }
}

Future<void> _showLevelUpDialog(
    BuildContext context, int newLevel, Color color) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black87,
    barrierLabel: 'Level Up',
    pageBuilder: (ctx, _, _) =>
        _LevelUpDialog(level: newLevel, color: color),
    transitionBuilder: (ctx, anim, _, child) {
      return ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
        child: FadeTransition(opacity: anim, child: child),
      );
    },
    transitionDuration: const Duration(milliseconds: 500),
  );
}

class _LevelUpDialog extends StatelessWidget {
  final int level;
  final Color color;

  const _LevelUpDialog({required this.level, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
          decoration: BoxDecoration(
            color: const Color(0xFF161628),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 48,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Glowing level badge
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'LVL',
                      style: TextStyle(
                        color: color.withValues(alpha: 0.7),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      '$level',
                      style: TextStyle(
                        color: color,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'LEVEL UP!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You reached Level $level',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'CONTINUE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
