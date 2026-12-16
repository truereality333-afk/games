import 'dart:async';

import 'package:flutter/foundation.dart';

import 'persistence/local_storage_player_progress_persistence.dart';
import 'persistence/player_progress_persistence.dart';

/// Encapsulates the player's progress.
class PlayerProgress extends ChangeNotifier {
  PlayerProgress({PlayerProgressPersistence? store})
    : _store = store ?? LocalStoragePlayerProgressPersistence() {
    unawaited(getLatestFromStore());
  }

  /// TODO: If needed, replace this with some other mechanism for saving
  ///       the player's progress. Currently, this uses the local storage
  ///       (i.e. NSUserDefaults on iOS, SharedPreferences on Android
  ///       or local storage on the web).
  final PlayerProgressPersistence _store;

  List<int> _levelsFinished = [];

  int _highScore = 0;

  /// Most mangoes collected in a single run, across all levels.
  int get highScore => _highScore;

  /// Records a finished run. Returns `true` if it is a new high score.
  bool submitRunScore(int score) {
    if (score <= _highScore) return false;
    _highScore = score;
    notifyListeners();
    unawaited(_store.saveHighScore(score));
    return true;
  }

  /// The times for the levels that the player has finished so far.
  List<int> get levels => _levelsFinished;

  /// Fetches the latest data from the backing persistence store.
  Future<void> getLatestFromStore() async {
    final levelsFinished = await _store.getFinishedLevels();
    final highScore = await _store.getHighScore();
    if (highScore != _highScore) {
      _highScore = highScore;
      notifyListeners();
    }
    if (!listEquals(_levelsFinished, levelsFinished)) {
      _levelsFinished = levelsFinished;
      notifyListeners();
    }
  }

  /// Resets the player's progress so it's like if they just started
  /// playing the game for the first time.
  void reset() {
    _store.reset();
    _levelsFinished.clear();
    _highScore = 0;
    notifyListeners();
  }

  /// Registers [level] as reached.
  ///
  /// If this is higher than [highestLevelReached], it will update that
  /// value and save it to the injected persistence store.
  void setLevelFinished(int level, int time) {
    if (level <= _levelsFinished.length) {
      final currentTime = _levelsFinished[level - 1];
      if (time < currentTime) {
        _levelsFinished[level - 1] = time;
        notifyListeners();
        unawaited(_store.saveLevelFinished(level, time));
      }
    } else {
      _levelsFinished.add(time);
      notifyListeners();
      unawaited(_store.saveLevelFinished(level, time));
    }
  }
}
