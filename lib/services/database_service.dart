import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/event.dart';
import '../models/participant.dart';

/// Service for managing SQLite database operations.
class DatabaseService {
  static Database? _database;
  static const String _dbName = 'event_checkin.db';
  static const int _dbVersion = 1;

  /// Returns the database instance, creating it if necessary.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initializes the database.
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  /// Creates the database tables.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE events (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        dateTime TEXT NOT NULL,
        maxCapacity INTEGER NOT NULL,
        checkedInCount INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE participants (
        id TEXT PRIMARY KEY,
        participantId TEXT NOT NULL,
        name TEXT NOT NULL,
        eventId TEXT NOT NULL,
        checkInTime TEXT NOT NULL,
        isCheckedIn INTEGER DEFAULT 1,
        FOREIGN KEY (eventId) REFERENCES events(id) ON DELETE CASCADE
      )
    ''');

    // Index for fast lookups during duplicate-check
    await db.execute('''
      CREATE UNIQUE INDEX idx_participant_event 
      ON participants(participantId, eventId)
    ''');
  }

  // ─── Event CRUD ────────────────────────────────────────────

  /// Inserts a new event.
  Future<void> insertEvent(Event event) async {
    final db = await database;
    await db.insert('events', event.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Returns all events ordered by creation date descending.
  Future<List<Event>> getEvents() async {
    final db = await database;
    final maps = await db.query('events', orderBy: 'createdAt DESC');
    return maps.map((m) => Event.fromMap(m)).toList();
  }

  /// Returns a single event by id.
  Future<Event?> getEvent(String id) async {
    final db = await database;
    final maps = await db.query('events', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Event.fromMap(maps.first);
  }

  /// Updates an event's checked-in count.
  Future<void> updateCheckedInCount(String eventId, int count) async {
    final db = await database;
    await db.update(
      'events',
      {'checkedInCount': count},
      where: 'id = ?',
      whereArgs: [eventId],
    );
  }

  /// Deletes an event and its participants.
  Future<void> deleteEvent(String eventId) async {
    final db = await database;
    await db.delete('participants', where: 'eventId = ?', whereArgs: [eventId]);
    await db.delete('events', where: 'id = ?', whereArgs: [eventId]);
  }

  // ─── Participant CRUD ──────────────────────────────────────

  /// Inserts a new participant check-in.
  Future<void> insertParticipant(Participant participant) async {
    final db = await database;
    await db.insert('participants', participant.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  }

  /// Checks if a participant is already checked in for an event.
  Future<bool> isParticipantCheckedIn(
      String participantId, String eventId) async {
    final db = await database;
    final result = await db.query(
      'participants',
      where: 'participantId = ? AND eventId = ?',
      whereArgs: [participantId, eventId],
    );
    return result.isNotEmpty;
  }

  /// Returns all participants for a given event, ordered by check-in time.
  Future<List<Participant>> getParticipants(String eventId) async {
    final db = await database;
    final maps = await db.query(
      'participants',
      where: 'eventId = ?',
      whereArgs: [eventId],
      orderBy: 'checkInTime DESC',
    );
    return maps.map((m) => Participant.fromMap(m)).toList();
  }

  /// Searches participants by ID or name within a given event.
  Future<List<Participant>> searchParticipants(
      String eventId, String query) async {
    final db = await database;
    final maps = await db.query(
      'participants',
      where:
          'eventId = ? AND (participantId LIKE ? OR name LIKE ?)',
      whereArgs: [eventId, '%$query%', '%$query%'],
      orderBy: 'checkInTime DESC',
    );
    return maps.map((m) => Participant.fromMap(m)).toList();
  }

  /// Returns the number of checked-in participants for a given event.
  Future<int> getCheckedInCount(String eventId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM participants WHERE eventId = ? AND isCheckedIn = 1',
      [eventId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Closes the database.
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
