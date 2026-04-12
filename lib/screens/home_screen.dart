import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/challenge.dart';
import '../models/user_profile.dart';
import '../providers/user_provider.dart';
import '../widgets/rank_badge.dart';
import '../widgets/xp_bar.dart';
import 'challenge_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final profile = user.profile!;
    final challenge = user.todayChallenge!;
    final completed = user.todayChallengeCompleted;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white54),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(profile: profile),
              const SizedBox(height: 24),
              XpBar(profile: profile),
              const SizedBox(height: 20),
              _StreakRow(streak: profile.streak),
              const SizedBox(height: 28),
              const Text(
                "TODAY'S CHALLENGE",
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.5,
                ),
              ),
              const SizedBox(height: 12),
              _ChallengeCard(
                challenge: challenge,
                completed: completed,
                xpReward: profile.xpRewardForLevel,
              ),
              const SizedBox(height: 20),
              _StatsRow(profile: profile),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final UserProfile profile;
  const _Header({required this.profile});

  String get _levelLabel => profile.isMaxLevel ? 'Max Level' : 'Level ${profile.level}';

  String get _fitnessLabel {
    switch (profile.fitnessLevel) {
      case FitnessLevel.beginner:     return 'Beginner';
      case FitnessLevel.intermediate: return 'Intermediate';
      case FitnessLevel.advanced:     return 'Advanced';
      case FitnessLevel.expert:       return 'Expert';
      case FitnessLevel.master:       return 'Master';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _levelLabel,
                style: TextStyle(
                  color: profile.color,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Fitness · $_fitnessLabel',
                style: const TextStyle(color: Colors.white38, fontSize: 13),
              ),
            ],
          ),
        ),
        RankBadge(profile: profile),
      ],
    );
  }
}

class _StreakRow extends StatelessWidget {
  final int streak;
  const _StreakRow({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF161628),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: streak > 0
              ? const Color(0xFFFF6D00).withValues(alpha: 0.4)
              : Colors.white10,
        ),
      ),
      child: Row(
        children: [
          Text(
            streak > 0 ? '🔥' : '❄️',
            style: const TextStyle(fontSize: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                streak == 0
                    ? 'No streak yet'
                    : '$streak-day streak',
                style: TextStyle(
                  color: streak > 0
                      ? const Color(0xFFFF6D00)
                      : Colors.white38,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                streak == 0
                    ? 'Complete today\'s challenge to start one'
                    : 'Keep it up — don\'t break the chain!',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final Challenge challenge;
  final bool completed;
  final int xpReward;

  const _ChallengeCard({
    required this.challenge,
    required this.completed,
    required this.xpReward,
  });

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: completed
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChallengeScreen(challenge: challenge),
                ),
              ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: completed ? Colors.white12 : const Color(0xFF7B61FF),
            width: 1.5,
          ),
          color: completed
              ? const Color(0xFF12122A)
              : const Color(0xFF7B61FF).withValues(alpha: 0.08),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _categoryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _categoryLabel,
                    style: TextStyle(
                      color: _categoryColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const Spacer(),
                if (completed)
                  const Icon(Icons.check_circle, color: Color(0xFF66BB6A), size: 20)
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7B61FF).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '+$xpReward XP',
                      style: const TextStyle(
                        color: Color(0xFF7B61FF),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              challenge.title,
              style: TextStyle(
                color: completed ? Colors.white38 : Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              challenge.effort,
              style: TextStyle(
                color: completed ? Colors.white24 : Colors.white54,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            if (!completed)
              const Row(
                children: [
                  Text(
                    'View challenge',
                    style: TextStyle(
                      color: Color(0xFF7B61FF),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios, color: Color(0xFF7B61FF), size: 12),
                ],
              )
            else
              const Text(
                'Completed today — come back tomorrow!',
                style: TextStyle(color: Colors.white24, fontSize: 13),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final UserProfile profile;
  const _StatsRow({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatBox(label: 'TOTAL XP', value: '${profile.totalXp}'),
        const SizedBox(width: 12),
        _StatBox(label: 'CHALLENGES', value: '${profile.completedCount}'),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF161628),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
