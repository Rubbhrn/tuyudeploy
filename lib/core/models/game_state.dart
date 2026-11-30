class GameState {
  static const experiencePerMascotLevel = 50;
  static const maxMascotLevel = 100;
  static const mascotRanks = <String>[
    'Nuevo compi',
    'Aprendiz',
    'Explorador',
    'Aventurero',
    'Amigo brillante',
    'Supercompañero',
    'Héroe de las emociones',
    'Campeón',
    'Estrella fugaz',
    'Leyenda de TuYu',
  ];

  GameState({
    required this.playerName,
    required this.avatarIdx,
    required this.mascotName,
    required this.grade,
    String? teacherEmail,
    String? teacherCode,
    int stars = 12,
    int starBalance = 12,
    this.experience = 0,
    this.wellbeing = 35,
    Set<int>? unlockedEmotions,
    Set<String>? completedGames,
    Set<String>? ownedAccessories,
    Set<String>? equippedAccessories,
  }) : _stars = _nonnegative(stars),
       _starBalance = _nonnegative(starBalance),
       teacherEmail = teacherEmail ?? teacherCode ?? '',
       unlockedEmotions = unlockedEmotions ?? <int>{},
       completedGames = completedGames ?? <String>{},
       ownedAccessories = ownedAccessories ?? <String>{},
       equippedAccessories = equippedAccessories ?? <String>{};

  String playerName;
  int avatarIdx;
  String mascotName;
  String grade;
  String teacherEmail;
  String get teacherCode => teacherEmail;
  set teacherCode(String value) => teacherEmail = value;
  int _stars;
  int _starBalance;
  int get stars => _stars;
  set stars(int value) => _stars = _nonnegative(value);
  int get starBalance => _starBalance;
  set starBalance(int value) => _starBalance = _nonnegative(value);
  int experience;
  int wellbeing;
  final Set<int> unlockedEmotions;
  final Set<String> completedGames;
  final Set<String> ownedAccessories;
  final Set<String> equippedAccessories;
  int? currentEmotion;
  String mascotMood = 'neutral';
  String? rouletteDate;

  static int _nonnegative(int value) => value < 0 ? 0 : value;

  /// Each of levels 2–10 keeps its historical 50 XP threshold. Thereafter,
  /// the cost grows by 5 XP per level (55 XP for level 11, 500 XP for 100).
  static int experienceForNextLevel(int currentLevel) =>
      experiencePerMascotLevel +
      (currentLevel > 9 ? (currentLevel - 9) * 5 : 0);

  static int experienceAtLevel(int level) {
    var total = 0;
    for (var current = 1; current < level.clamp(1, maxMascotLevel); current++) {
      total += experienceForNextLevel(current);
    }
    return total;
  }

  int get mascotLevel {
    var level = 1;
    var remaining = experience < 0 ? 0 : experience;
    while (level < maxMascotLevel &&
        remaining >= experienceForNextLevel(level)) {
      remaining -= experienceForNextLevel(level);
      level++;
    }
    return level;
  }

  int get mascotLevelProgress => mascotLevel == maxMascotLevel
      ? experienceForNextLevel(maxMascotLevel - 1)
      : experience - experienceAtLevel(mascotLevel);
  int get experienceToNextMascotLevel => mascotLevel == maxMascotLevel
      ? 0
      : experienceForNextLevel(mascotLevel) - mascotLevelProgress;
  String get mascotRank =>
      mascotRanks[mascotLevel - 1 < mascotRanks.length
          ? mascotLevel - 1
          : mascotRanks.length - 1];
  String? get nextMascotRank => mascotLevel == maxMascotLevel
      ? null
      : mascotRanks[(mascotLevel < mascotRanks.length)
            ? mascotLevel
            : mascotRanks.length - 1];

  // Mantiene compatibilidad con las pantallas que ya consultaban el nivel.
  int get level => mascotLevel;
  int get levelProgress => mascotLevelProgress;

  Map<String, Object?> toJson() => {
    'playerName': playerName,
    'avatarIdx': avatarIdx,
    'mascotName': mascotName,
    'grade': grade,
    'stars': stars,
    'starBalance': starBalance,
    'experience': experience,
    'wellbeing': wellbeing,
    'unlockedEmotions': unlockedEmotions.toList(),
    'completedGames': completedGames.toList(),
    'ownedAccessories': ownedAccessories.toList(),
    'equippedAccessories': equippedAccessories.toList(),
    'currentEmotion': currentEmotion,
    'mascotMood': mascotMood,
    'rouletteDate': rouletteDate,
  };

  factory GameState.fromJson(Map<String, dynamic> json) {
    final game = GameState(
      playerName: json['playerName'] as String? ?? '',
      avatarIdx: (json['avatarIdx'] as num?)?.toInt() ?? 0,
      mascotName: json['mascotName'] as String? ?? 'Bruno',
      grade: json['grade'] as String? ?? 'lower',
      teacherEmail: json['teacherEmail'] as String? ?? '',
      stars: (json['stars'] as num?)?.toInt() ?? 12,
      starBalance: (json['starBalance'] as num?)?.toInt() ?? 12,
      experience: (json['experience'] as num?)?.toInt() ?? 0,
      wellbeing: (json['wellbeing'] as num?)?.toInt() ?? 35,
      unlockedEmotions: (json['unlockedEmotions'] as List? ?? const [])
          .whereType<num>()
          .map((value) => value.toInt())
          .toSet(),
      completedGames: (json['completedGames'] as List? ?? const [])
          .whereType<String>()
          .toSet(),
      ownedAccessories: (json['ownedAccessories'] as List? ?? const [])
          .whereType<String>()
          .toSet(),
      equippedAccessories: (json['equippedAccessories'] as List? ?? const [])
          .whereType<String>()
          .toSet(),
    );
    game.currentEmotion = (json['currentEmotion'] as num?)?.toInt();
    game.mascotMood = json['mascotMood'] as String? ?? 'neutral';
    game.rouletteDate = json['rouletteDate'] as String?;
    return game;
  }

  void addReward(
    int reward,
    String gameId, {
    int? xp,
    bool repeatable = false,
  }) {
    if (completedGames.add(gameId) || repeatable) {
      stars += reward;
      starBalance += reward;
      experience += xp ?? reward * 5;
    }
    wellbeing = (wellbeing + 8).clamp(0, 100);
  }
}
