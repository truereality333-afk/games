/// Yard Dash level progression. Each level is faster than the one before it
/// and needs more mangoes to clear. Clearing a level unlocks the next one.
const gameLevels = <GameLevel>[
  (number: 1, name: 'Front Yard', winScore: 5, canSpawnTall: false),
  (number: 2, name: 'Lane Way', winScore: 8, canSpawnTall: false),
  (number: 3, name: 'Market Street', winScore: 12, canSpawnTall: true),
  (number: 4, name: 'Coronation Rush', winScore: 16, canSpawnTall: true),
  // winScore 0 = endless: no finish line, just chase the high score.
  (number: 5, name: 'Mango Season', winScore: 0, canSpawnTall: true),
];

extension GameLevelX on GameLevel {
  bool get isEndless => winScore <= 0;
}

typedef GameLevel = ({
  int number,
  String name,
  int winScore,
  bool canSpawnTall,
});
