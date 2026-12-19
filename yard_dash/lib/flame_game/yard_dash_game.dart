import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../audio/audio_controller.dart';
import '../level_selection/levels.dart';
import '../player_progress/player_progress.dart';
import 'components/background.dart';
import 'yard_world.dart';

/// This is the base of the game which is added to the [GameWidget].
///
/// This class defines a few different properties for the game:
///  - That it should run collision detection, this is done through the
///  [HasCollisionDetection] mixin.
///  - That it should have a [FixedResolutionViewport] with a size of 1600x720,
///  this means that even if you resize the window, the game itself will keep
///  the defined virtual resolution.
///  - That the default world that the camera is looking at should be the
///  [YardWorld].
///
/// Note that both of the last are passed in to the super constructor, they
/// could also be set inside of `onLoad` for example.
class YardDashGame extends FlameGame<YardWorld> with HasCollisionDetection {
  YardDashGame({
    required this.level,
    required this.playerProgress,
    required this.audioController,
  }) : super(
         world: YardWorld(level: level, playerProgress: playerProgress),
         camera: CameraComponent.withFixedResolution(width: 1600, height: 720),
       );

  /// What the properties of the level that is played has.
  final GameLevel level;

  final PlayerProgress playerProgress;

  /// A helper for playing sound effects and background audio.
  final AudioController audioController;

  /// In the [onLoad] method you load different type of assets and set things
  /// that only needs to be set once when the level starts up.
  @override
  Future<void> onLoad() async {
    // The backdrop is a static layer behind the world that the camera is
    // looking at, so here we add our parallax background.
    camera.backdrop.add(Background(speed: world.speed));

    // With the `TextPaint` we define what properties the text that we are going
    // to render will have, like font family, size and color in this instance.
    final textRenderer = TextPaint(
      style: const TextStyle(
        fontSize: 30,
        color: Colors.white,
        fontFamily: 'Press Start 2P',
      ),
    );

    String scoreText(int score) => level.isEndless
        ? 'Mangoes: $score'
        : 'Mangoes: $score / ${level.winScore}';

    final scoreComponent = TextComponent(
      text: scoreText(0),
      position: Vector2.all(30),
      textRenderer: textRenderer,
    );
    camera.viewport.add(scoreComponent);

    final bestComponent = TextComponent(
      text: 'Best: ${playerProgress.highScore}',
      position: Vector2(30, 75),
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 20,
          color: Color(0xFFFFCD00),
          fontFamily: 'Press Start 2P',
        ),
      ),
    );
    camera.viewport.add(bestComponent);

    world.scoreNotifier.addListener(() {
      scoreComponent.text = scoreText(world.scoreNotifier.value);
    });
  }
}
