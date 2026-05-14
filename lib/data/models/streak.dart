class Streak {
  final int id;
  final int currentStreak;
  final int longestStreak;
  final int totalXp;
  final int level;
  final DateTime? lastCheckIn;

  Streak({
    this.id = 1,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalXp = 0,
    this.level = 1,
    this.lastCheckIn,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'total_xp': totalXp,
      'level': level,
      'last_check_in': lastCheckIn?.toIso8601String(),
    };
  }

  factory Streak.fromMap(Map<String, dynamic> map) {
    return Streak(
      id: map['id'] ?? 1,
      currentStreak: map['current_streak'] ?? 0,
      longestStreak: map['longest_streak'] ?? 0,
      totalXp: map['total_xp'] ?? 0,
      level: map['level'] ?? 1,
      lastCheckIn: map['last_check_in'] != null
          ? DateTime.parse(map['last_check_in'])
          : null,
    );
  }

  Streak copyWith({
    int? id,
    int? currentStreak,
    int? longestStreak,
    int? totalXp,
    int? level,
    DateTime? lastCheckIn,
  }) {
    return Streak(
      id: id ?? this.id,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalXp: totalXp ?? this.totalXp,
      level: level ?? this.level,
      lastCheckIn: lastCheckIn ?? this.lastCheckIn,
    );
  }
}

/// XP needed per level
int xpForLevel(int level) {
  if (level <= 1) return 0;
  final levels = [0, 100, 300, 600, 1000, 1500, 2500, 4000, 6000, 10000];
  if (level >= levels.length) return 10000;
  return levels[level - 1];
}

/// Level titles
String levelTitle(int level) {
  const titles = [
    'Newcomer',
    'Beginner',
    'Apprentice',
    'Fighter',
    'Warrior',
    'Champion',
    'Hero',
    'Legend',
    'Titan',
    'Apex',
  ];
  if (level <= 0) return titles[0];
  if (level > titles.length) return titles.last;
  return titles[level - 1];
}