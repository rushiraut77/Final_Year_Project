import 'package:flutter/foundation.dart';

class UserProvider extends ChangeNotifier {
  String _name = 'Alex Johnson';
  String _email = 'alex.johnson@email.com';
  int _age = 28;
  int _height = 175; // cm
  int _weight = 72; // kg
  int _targetWeight = 70;
  int _totalWorkouts = 48;
  int _totalReps = 1240;
  int _streak = 7;

  // Getters
  String get name => _name;
  String get email => _email;
  int get age => _age;
  int get height => _height;
  int get weight => _weight;
  int get targetWeight => _targetWeight;
  int get totalWorkouts => _totalWorkouts;
  int get totalReps => _totalReps;
  int get streak => _streak;

  double get bmi => _weight / ((_height / 100) * (_height / 100));

  // Setters
  void updateProfile({
    String? name,
    String? email,
    int? age,
    int? height,
    int? weight,
    int? targetWeight,
  }) {
    if (name != null) _name = name;
    if (email != null) _email = email;
    if (age != null) _age = age;
    if (height != null) _height = height;
    if (weight != null) _weight = weight;
    if (targetWeight != null) _targetWeight = targetWeight;
    notifyListeners();
  }

  void incrementWorkout() {
    _totalWorkouts++;
    notifyListeners();
  }

  void addReps(int reps) {
    _totalReps += reps;
    notifyListeners();
  }

  void incrementStreak() {
    _streak++;
    notifyListeners();
  }
}
