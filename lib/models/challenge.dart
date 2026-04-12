enum ChallengeCategory { cardio, strength, flexibility }

enum FitnessLevel { beginner, intermediate, advanced, expert, master }

class Challenge {
  final String id;
  final String title;
  final String description;
  final String effort; // e.g. "3 km", "3x10 reps", "30 min"
  final ChallengeCategory category;
  final FitnessLevel level;

  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.effort,
    required this.category,
    required this.level,
  });
}
