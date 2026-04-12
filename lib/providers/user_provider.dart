import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/challenges.dart';
import '../models/challenge.dart';
import '../models/user_profile.dart';

const _keyFitnessLevel = 'fitness_level';
const _keyTotalXp = 'total_xp';
const _keyCompletedIds = 'completed_ids';
const _keyOnboardingDone = 'onboarding_done';
const _keyStreak = 'streak';
const _keyLastCompleted = 'last_completed_date';

class UserProvider extends ChangeNotifier {
  UserProfile? _profile;
  bool _onboardingDone = false;
  bool _loaded = false;

  UserProfile? get profile => _profile;
  bool get onboardingDone => _onboardingDone;
  bool get loaded => _loaded;

  Challenge? get todayChallenge =>
      _profile == null ? null : todaysChallenge(_profile!.fitnessLevel);

  bool get todayChallengeCompleted {
    if (_profile == null || todayChallenge == null) return false;
    final key = _todayKey(todayChallenge!.id);
    return _profile!.completedChallengeIds.contains(key);
  }

  String _todayKey(String challengeId) {
    final now = DateTime.now();
    return '${challengeId}_${now.year}_${now.month}_${now.day}';
  }

  String _dateString(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get _todayString => _dateString(DateTime.now());

  String get _yesterdayString =>
      _dateString(DateTime.now().subtract(const Duration(days: 1)));

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _onboardingDone = prefs.getBool(_keyOnboardingDone) ?? false;

      if (_onboardingDone) {
        final levelIndex = (prefs.getInt(_keyFitnessLevel) ?? 0)
            .clamp(0, FitnessLevel.values.length - 1);
        final totalXp = (prefs.getInt(_keyTotalXp) ?? 0).clamp(0, 999999);
        final completedList = prefs.getStringList(_keyCompletedIds) ?? [];
        final lastCompleted = prefs.getString(_keyLastCompleted) ?? '';
        int streak = (prefs.getInt(_keyStreak) ?? 0).clamp(0, 9999);

        // Reset streak if the user missed yesterday
        if (streak > 0 &&
            lastCompleted != _todayString &&
            lastCompleted != _yesterdayString) {
          streak = 0;
          try {
            await prefs.setInt(_keyStreak, 0);
          } catch (e) {
            debugPrint('LiveUp: failed to reset streak: $e');
          }
        }

        _profile = UserProfile(
          fitnessLevel: FitnessLevel.values[levelIndex],
          totalXp: totalXp,
          streak: streak,
          completedChallengeIds: completedList.toSet(),
        );
      }
    } catch (e) {
      // Treat any storage failure as a fresh install rather than crashing.
      debugPrint('LiveUp: failed to load user data, starting fresh: $e');
      _onboardingDone = false;
      _profile = null;
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> completeOnboarding(FitnessLevel level) async {
    _profile = UserProfile(
      fitnessLevel: level,
      totalXp: 0,
      streak: 0,
      completedChallengeIds: {},
    );
    _onboardingDone = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyOnboardingDone, true);
      await prefs.setInt(_keyFitnessLevel, level.index);
      await prefs.setInt(_keyTotalXp, 0);
      await prefs.setInt(_keyStreak, 0);
      await prefs.setStringList(_keyCompletedIds, []);
    } catch (e) {
      debugPrint('LiveUp: failed to save onboarding: $e');
    }
  }

  Future<void> completeChallenge() async {
    if (_profile == null || todayChallenge == null) return;
    if (todayChallengeCompleted) return;

    String lastCompleted = '';
    try {
      final prefs = await SharedPreferences.getInstance();
      lastCompleted = prefs.getString(_keyLastCompleted) ?? '';
    } catch (e) {
      debugPrint('LiveUp: failed to read last completed date: $e');
    }

    // Update streak
    int newStreak;
    if (lastCompleted == _yesterdayString) {
      newStreak = _profile!.streak + 1;
    } else if (lastCompleted == _todayString) {
      newStreak = _profile!.streak;
    } else {
      newStreak = 1;
    }

    final key = _todayKey(todayChallenge!.id);
    final newCompleted = {..._profile!.completedChallengeIds, key};
    final newXp = _profile!.totalXp + _profile!.xpRewardForLevel;

    _profile = _profile!.copyWith(
      totalXp: newXp,
      streak: newStreak,
      completedChallengeIds: newCompleted,
    );
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyTotalXp, newXp);
      await prefs.setInt(_keyStreak, newStreak);
      await prefs.setString(_keyLastCompleted, _todayString);
      await prefs.setStringList(_keyCompletedIds, newCompleted.toList());
    } catch (e) {
      debugPrint('LiveUp: failed to persist challenge completion: $e');
    }
  }

  Future<void> updateFitnessLevel(FitnessLevel level) async {
    if (_profile == null) return;
    _profile = _profile!.copyWith(fitnessLevel: level);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyFitnessLevel, level.index);
    } catch (e) {
      debugPrint('LiveUp: failed to save fitness level: $e');
    }
  }

  Future<void> resetProgress() async {
    _profile = null;
    _onboardingDone = false;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      debugPrint('LiveUp: failed to clear storage: $e');
    }
  }
}
