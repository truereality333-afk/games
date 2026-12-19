import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nes_ui/nes_ui.dart';
import 'package:provider/provider.dart';

import '../audio/audio_controller.dart';
import '../level_selection/levels.dart';
import '../player_progress/player_progress.dart';
import 'game_over_dialog.dart';
import 'level_cleared_dialog.dart';
import 'yard_dash_game.dart';

/// Hosts the Flame game and the Flutter overlays shown on top of it.
class GameScreen extends StatelessWidget {
  const GameScreen({required this.level, super.key});

  final GameLevel level;

  static const String levelClearedKey = 'level_cleared';
  static const String gameOverKey = 'game_over';
  static const String backButtonKey = 'back_button';

  @override
  Widget build(BuildContext context) {
    final audioController = context.read<AudioController>();
    return Scaffold(
      body: GameWidget<YardDashGame>(
        key: const Key('play session'),
        game: YardDashGame(
          level: level,
          playerProgress: context.read<PlayerProgress>(),
          audioController: audioController,
        ),
        overlayBuilderMap: {
          backButtonKey: (BuildContext context, YardDashGame game) {
            return Positioned(
              top: 20,
              right: 10,
              child: NesButton(
                type: NesButtonType.normal,
                onPressed: GoRouter.of(context).pop,
                child: NesIcon(iconData: NesIcons.leftArrowIndicator),
              ),
            );
          },
          levelClearedKey: (BuildContext context, YardDashGame game) {
            return LevelClearedDialog(
              level: level,
              levelCompletedIn: game.world.levelCompletedIn,
              score: game.world.scoreNotifier.value,
              newHighScore: game.world.newHighScore,
            );
          },
          gameOverKey: (BuildContext context, YardDashGame game) {
            return GameOverDialog(
              level: level,
              score: game.world.scoreNotifier.value,
              newHighScore: game.world.newHighScore,
            );
          },
        },
      ),
    );
  }
}
