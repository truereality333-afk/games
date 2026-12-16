import 'dart:core';

import 'player_progress_persistence.dart';

/// An in-memory implementation of [PlayerProgressPersistence].
/// Useful for testing.
class MemoryOnlyPlayerProgressPersistence implements PlayerProgressPersistence {
  final levels = <int>[];
  int highScore = 0;

  @override
  Future<int> getHighScore() async => highScore;

  @override
  Future<void> saveHighScore(int score) async {
    highScore = score;
  }

  @override
  Future<List<int>> getFinishedLevels() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return levels;
  }

  @override
  Future<void> saveLevelFinished(int level, int time) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (level < levels.length - 1 && levels[level - 1] > time) {
      levels[level - 1] = time;
    }
  }

  @override
  Future<void> reset() async {
    levels.clear();
    highScore = 0;
  }
}
