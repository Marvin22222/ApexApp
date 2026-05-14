import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/streak.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('apex.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user (
        id INTEGER PRIMARY KEY,
        current_streak INTEGER DEFAULT 0,
        longest_streak INTEGER DEFAULT 0,
        total_xp INTEGER DEFAULT 0,
        level INTEGER DEFAULT 1,
        last_check_in TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE streaks (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL UNIQUE,
        is_clean INTEGER NOT NULL,
        xp_earned INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE relapses (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        triggers TEXT,
        intensity INTEGER,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE check_ins (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL UNIQUE,
        mood INTEGER NOT NULL,
        energy INTEGER NOT NULL,
        stress INTEGER NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE achievements (
        id TEXT PRIMARY KEY,
        badge_id TEXT NOT NULL,
        earned_at TEXT NOT NULL
      )
    ''');

    // Insert default user
    await db.insert('user', {'id': 1});

    // Insert first achievement (welcome)
    await db.insert('achievements', {
      'id': 'welcome',
      'badge_id': 'welcome',
      'earned_at': DateTime.now().toIso8601String(),
    });
  }

  // User/Streak operations
  Future<Streak> getStreak() async {
    final db = await database;
    final maps = await db.query('user', where: 'id = ?', whereArgs: [1]);
    if (maps.isEmpty) {
      return Streak();
    }
    return Streak.fromMap(maps.first);
  }

  Future<void> updateStreak(Streak streak) async {
    final db = await database;
    await db.update(
      'user',
      streak.toMap(),
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // Check if date has entry
  Future<bool> hasCheckIn(String date) async {
    final db = await database;
    final result = await db.query(
      'check_ins',
      where: 'date = ?',
      whereArgs: [date],
    );
    return result.isNotEmpty;
  }

  // Get monthly data for calendar
  Future<List<Map<String, dynamic>>> getMonthData(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0);

    return await db.query(
      'check_ins',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
    );
  }

  // Get relapses for a date
  Future<List<Map<String, dynamic>>> getRelapsesForDate(String date) async {
    final db = await database;
    return await db.query(
      'relapses',
      where: 'date = ?',
      whereArgs: [date],
    );
  }

  // Save relapse
  Future<void> saveRelapse(Relapse relapse) async {
    final db = await database;
    await db.insert(
      'relapses',
      relapse.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Save check-in
  Future<void> saveCheckIn({
    required String id,
    required String date,
    required int mood,
    required int energy,
    required int stress,
    String? note,
  }) async {
    final db = await database;
    await db.insert(
      'check_ins',
      {
        'id': id,
        'date': date,
        'mood': mood,
        'energy': energy,
        'stress': stress,
        'note': note,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Award XP
  Future<void> awardXp(int xp) async {
    final streak = await getStreak();
    final newTotalXp = streak.totalXp + xp;

    // Check for level up
    int newLevel = streak.level;
    while (newTotalXp >= xpForLevel(newLevel + 1)) {
      newLevel++;
    }

    await updateStreak(streak.copyWith(
      totalXp: newTotalXp,
      level: newLevel,
    ));
  }

  // Get all achievements
  Future<List<Map<String, dynamic>>> getAchievements() async {
    final db = await database;
    return await db.query('achievements');
  }

  // Save achievement
  Future<void> saveAchievement(String id, String badgeId) async {
    final db = await database;
    await db.insert(
      'achievements',
      {
        'id': id,
        'badge_id': badgeId,
        'earned_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }
}