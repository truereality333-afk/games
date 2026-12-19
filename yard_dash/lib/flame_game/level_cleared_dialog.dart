import 'package:flutter/material.dart';
import 'package:nes_ui/nes_ui.dart';
import 'package:provider/provider.dart';

import '../level_selection/levels.dart';
import '../style/palette.dart';
import 'run_end_navigation.dart';

/// Shown when a level's mango target is reached.
class LevelClearedDialog extends StatelessWidget {
  const LevelClearedDialog({
    super.key,
    required this.level,
    required this.levelCompletedIn,
    required this.score,
    required this.newHighScore,
  });

  final GameLevel level;
  final int levelCompletedIn;
  final int score;
  final bool newHighScore;

  @override
  Widget build(BuildContext context) {
    final palette = context.read<Palette>();
    return Center(
      child: NesContainer(
        width: 460,
        height: 340,
        backgroundColor: palette.backgroundPlaySession.color,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Wicked!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              '${level.name} cleared in $levelCompletedIn s.',
              textAlign: TextAlign.center,
            ),
            if (newHighScore) ...[
              const SizedBox(height: 8),
              const Text('NEW HIGH SCORE!', textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            if (level.number < gameLevels.length) ...[
              NesButton(
                onPressed: () =>
                    goAfterRun(context, '/play/session/${level.number + 1}'),
                type: NesButtonType.primary,
                child: const Text('Next level'),
              ),
              const SizedBox(height: 12),
            ],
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
