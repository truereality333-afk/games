import 'package:flutter/material.dart';
import 'package:nes_ui/nes_ui.dart';
import 'package:provider/provider.dart';

import '../level_selection/levels.dart';
import '../player_progress/player_progress.dart';
import '../style/palette.dart';
import 'run_end_navigation.dart';

/// Shown when the runner crashes into an obstacle.
class GameOverDialog extends StatelessWidget {
  const GameOverDialog({
    super.key,
    required this.level,
    required this.score,
    required this.newHighScore,
  });

  final GameLevel level;
  final int score;
  final bool newHighScore;

  @override
  Widget build(BuildContext context) {
    final palette = context.read<Palette>();
    final best = context.read<PlayerProgress>().highScore;
    return Center(
      child: NesContainer(
        width: 460,
        height: 330,
        backgroundColor: palette.backgroundPlaySession.color,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Bumped!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text('Mangoes: $score', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              newHighScore ? 'NEW HIGH SCORE!' : 'Best: $best',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            NesButton(
              onPressed: () =>
                  goAfterRun(context, '/play/session/${level.number}'),
              type: NesButtonType.primary,
              child: const Text('Run again'),
            ),
            const SizedBox(height: 12),
            NesButton(
              onPressed: () => goAfterRun(context, '/play'),
              type: NesButtonType.normal,
              child: const Text('Levels'),
            ),
          ],
        ),
      ),
    );
  }
}
