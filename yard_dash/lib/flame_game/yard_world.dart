import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/experimental.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../level_selection/levels.dart';
import '../player_progress/player_progress.dart';
import 'components/mango.dart';
import 'components/obstacle.dart';
import 'components/player.dart';
import 'game_screen.dart';

/// The yard and market street the runner dashes through.
///
/// Mangoes give points. Reaching the level's target clears the level and
/// unlocks the next one. Hitting a crate, coconut or fruit basket ends the run.
class YardWorld extends World with TapCallbacks, HasGameReference {
  YardWorld({
    required this.level,
    required this.playerProgress,
    Random? random,
  }) : _random = random ?? Random();

  final GameLevel level;
  final PlayerProgress playerProgress;

  /// How fast the street scrolls, in virtual pixels per second.
  late double speed = _calculateSpeed(level.number);

  /// Mangoes collected in the current run.
  final scoreNotifier = ValueNotifier(0);
  late final Player player;
  late final DateTime timeStarted;
  Vector2 get size => (parent as FlameGame).size;

  /// Seconds the level took, set when the level is cleared.
  int levelCompletedIn = 0;

  /// Whether the last finished run set a new high score.
  bool newHighScore = false;

  bool _runOver = false;

  final Random _random;

  final double gravity = 30;

  late final double groundLevel = (size.y / 2) - (size.y / 5);

  @override
  Future<void> onLoad() async {
    timeStarted = DateTime.now();

    player = Player(
      position: Vector2(-size.x / 3, groundLevel - 900),
      addScore: addScore,
      onCrash: _onCrash,
    );
    add(player);

    add(
      SpawnComponent.periodRange(
        factory: (_) =>
            Obstacle.random(random: _random, canSpawnTall: level.canSpawnTall),
        minPeriod: _obstacleMinPeriod(level.number),
        maxPeriod: _obstacleMinPeriod(level.number) + 1.5,
        area: Rectangle.fromPoints(
          Vector2(size.x / 2, groundLevel),
          Vector2(size.x / 2, groundLevel),
        ),
        random: _random,
      ),
    );

    add(
      SpawnComponent.periodRange(
        factory: (_) => Mango(),
        minPeriod: 1.5,
        maxPeriod: 3.5,
        area: Rectangle.fromPoints(
          Vector2(size.x / 2, -size.y / 2 + Mango.spriteSize.y),
          Vector2(size.x / 2, groundLevel - Mango.spriteSize.y / 2),
        ),
        random: _random,
      ),
    );

    scoreNotifier.addListener(() {
      if (_runOver || level.isEndless) return;
      if (scoreNotifier.value >= level.winScore) {
        _runOver = true;
        final levelTime =
            (DateTime.now().millisecondsSinceEpoch -
                timeStarted.millisecondsSinceEpoch) /
            1000;
        levelCompletedIn = levelTime.round();
        playerProgress.setLevelFinished(level.number, levelCompletedIn);
        newHighScore = playerProgress.submitRunScore(scoreNotifier.value);
        game.pauseEngine();
        game.overlays.add(GameScreen.levelClearedKey);
      }
    });
  }

  void _onCrash() {
    if (_runOver) return;
    _runOver = true;
    newHighScore = playerProgress.submitRunScore(scoreNotifier.value);
    // Let the hurt effect play for a moment before pausing.
    Future<void>.delayed(const Duration(milliseconds: 600), () {
      if (!isMounted) return;
      game.pauseEngine();
      game.overlays.add(GameScreen.gameOverKey);
    });
  }

  @override
  void onMount() {
    super.onMount();
    game.overlays.add(GameScreen.backButtonKey);
  }

  @override
  void onRemove() {
    game.overlays.remove(GameScreen.backButtonKey);
  }

  void addScore({int amount = 1}) {
    if (_runOver) return;
    scoreNotifier.value += amount;
  }

  /// Tapping anywhere above the runner makes it jump in that direction.
  @override
  void onTapDown(TapDownEvent event) {
    if (_runOver) return;
    final towards = (event.localPosition - player.position)..normalize();
    if (towards.y.isNegative) {
      player.jump(towards);
    }
  }

  static double _calculateSpeed(int level) => 350 + (level * 100);

  static double _obstacleMinPeriod(int level) => max(1.4, 3.4 - level * 0.35);
}
