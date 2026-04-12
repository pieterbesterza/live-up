import 'package:flutter/material.dart';
import '../models/challenge.dart';

class FitnessLevelInfo {
  final FitnessLevel level;
  final String label;
  final String description;
  final IconData icon;

  const FitnessLevelInfo({
    required this.level,
    required this.label,
    required this.description,
    required this.icon,
  });
}

const List<FitnessLevelInfo> fitnessLevelData = [
  FitnessLevelInfo(
    level: FitnessLevel.beginner,
    label: 'Beginner',
    description: 'Little to no exercise habit. Starting fresh.',
    icon: Icons.directions_walk,
  ),
  FitnessLevelInfo(
    level: FitnessLevel.intermediate,
    label: 'Intermediate',
    description: 'Exercise a few times a week. Comfortable with basics.',
    icon: Icons.directions_run,
  ),
  FitnessLevelInfo(
    level: FitnessLevel.advanced,
    label: 'Advanced',
    description: 'Train regularly. Good strength and endurance base.',
    icon: Icons.fitness_center,
  ),
  FitnessLevelInfo(
    level: FitnessLevel.expert,
    label: 'Expert',
    description: 'High performance. Pushing limits consistently.',
    icon: Icons.bolt,
  ),
  FitnessLevelInfo(
    level: FitnessLevel.master,
    label: 'Master',
    description: 'Elite level. Near peak human performance.',
    icon: Icons.military_tech,
  ),
];
