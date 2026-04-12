import 'dart:math';
import 'package:flutter/material.dart';
import 'challenge.dart';

// XP formula: total XP needed for level N = 25 * N * (N - 1)
// XP to advance from level N to N+1 = N * 50
// Level cap: 100
//
// Inverse (O(1)): N = floor((1 + sqrt(1 + 4*xp/25)) / 2).clamp(1, 100)

int xpRequiredForLevel(int level) {
  if (level <= 1) return 0;
  return 25 * level * (level - 1);
}

Color levelColor(int level) {
  if (level >= 90) return const Color(0xFFEF5350); // red
  if (level >= 75) return const Color(0xFF29B6F6); // blue
  if (level >= 60) return const Color(0xFFFFD600); // gold
  if (level >= 40) return const Color(0xFF78909C); // silver
  if (level >= 20) return const Color(0xFFCD7F32); // bronze
  return const Color(0xFF9E9E9E);                  // grey
}

class UserProfile {
  final FitnessLevel fitnessLevel;
  final int totalXp;
  final int streak;
  final Set<String> completedChallengeIds;

  const UserProfile({
    required this.fitnessLevel,
    required this.totalXp,
    required this.streak,
    required this.completedChallengeIds,
  });

  // O(1) level calculation using quadratic inverse formula.
  // Derived from: xpRequiredForLevel(N) = 25*N*(N-1)
  // Solving: N = floor((1 + sqrt(1 + 4*xp/25)) / 2)
  int get level {
    if (totalXp <= 0) return 1;
    final n = ((1 + sqrt(1 + 4 * totalXp / 25)) / 2).floor();
    return n.clamp(1, 100);
  }

  bool get isMaxLevel => level >= 100;

  int get xpForCurrentLevel => xpRequiredForLevel(level);

  int get xpForNextLevel =>
      isMaxLevel ? xpRequiredForLevel(100) : xpRequiredForLevel(level + 1);

  double get levelProgress {
    if (isMaxLevel) return 1.0;
    final base = xpForCurrentLevel;
    final target = xpForNextLevel;
    if (target == base) return 1.0;
    return ((totalXp - base) / (target - base)).clamp(0.0, 1.0);
  }

  int get xpToNextLevel => isMaxLevel ? 0 : xpForNextLevel - totalXp;

  Color get color => levelColor(level);

  int get xpRewardForLevel {
    switch (fitnessLevel) {
      case FitnessLevel.beginner:     return 100;
      case FitnessLevel.intermediate: return 150;
      case FitnessLevel.advanced:     return 225;
      case FitnessLevel.expert:       return 325;
      case FitnessLevel.master:       return 450;
    }
  }

  int get completedCount => completedChallengeIds.length;

  UserProfile copyWith({
    FitnessLevel? fitnessLevel,
    int? totalXp,
    int? streak,
    Set<String>? completedChallengeIds,
  }) {
    return UserProfile(
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      totalXp: totalXp ?? this.totalXp,
      streak: streak ?? this.streak,
      completedChallengeIds: completedChallengeIds ?? this.completedChallengeIds,
    );
  }
}
