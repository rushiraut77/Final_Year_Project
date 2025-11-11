import 'package:flutter/material.dart';
class Exercise {
  final String name;
  final String description;
  final String icon;
  final String difficulty;
  final List<Color> gradientColors;

  Exercise({
    required this.name,
    required this.description,
    required this.icon,
    required this.difficulty,
    required this.gradientColors,
  });

  static List<Exercise> getAllExercises() {
    return [
      Exercise(
        name: 'Push Ups',
        description: 'Upper body strength',
        icon: '💪',
        difficulty: 'Beginner',
        gradientColors: [Color(0xFF3b82f6), Color(0xFF06b6d4)],
      ),
      Exercise(
        name: 'Squats',
        description: 'Lower body strength',
        icon: '🦵',
        difficulty: 'Beginner',
        gradientColors: [Color(0xFF10b981), Color(0xFF14b8a6)],
      ),
      Exercise(
        name: 'Lunges',
        description: 'Leg and glute workout',
        icon: '👟',
        difficulty: 'Intermediate',
        gradientColors: [Color(0xFFa855f7), Color(0xFFec4899)],
      ),
      Exercise(
        name: 'Plank',
        description: 'Core stability',
        icon: '🧘',
        difficulty: 'Beginner',
        gradientColors: [Color(0xFFf59e0b), Color(0xFFf97316)],
      ),
      Exercise(
        name: 'Jumping Jacks',
        description: 'Cardio warmup',
        icon: '🤸',
        difficulty: 'Beginner',
        gradientColors: [Color(0xFFf43f5e), Color(0xFFec4899)],
      ),
      Exercise(
        name: 'Bicep Curls',
        description: 'Arm strengthening',
        icon: '💪',
        difficulty: 'Beginner',
        gradientColors: [Color(0xFF6366f1), Color(0xFFa855f7)],
      ),
      Exercise(
        name: 'Shoulder Press',
        description: 'Shoulder workout',
        icon: '🏋️',
        difficulty: 'Intermediate',
        gradientColors: [Color(0xFF8b5cf6), Color(0xFFa855f7)],
      ),
      Exercise(
        name: 'Deadlifts',
        description: 'Full body power',
        icon: '⚡',
        difficulty: 'Advanced',
        gradientColors: [Color(0xFFef4444), Color(0xFFf97316)],
      ),
      Exercise(
        name: 'Burpees',
        description: 'High intensity cardio',
        icon: '🔥',
        difficulty: 'Advanced',
        gradientColors: [Color(0xFFf97316), Color(0xFFef4444)],
      ),
      Exercise(
        name: 'Mountain Climbers',
        description: 'Core and cardio',
        icon: '⛰️',
        difficulty: 'Intermediate',
        gradientColors: [Color(0xFF0ea5e9), Color(0xFF3b82f6)],
      ),
    ];
  }
}


