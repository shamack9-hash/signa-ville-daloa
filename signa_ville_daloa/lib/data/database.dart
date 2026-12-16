import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../core/constants.dart';
import 'demo_data.dart';

/// Ouverture et création de la base SQLite locale.
class AppDatabase {
  AppDatabase._();

  static Database? _db;

  static Future<Database> get instance async => _db ??= await _open();

  static Future<Database> _open() async {
    final path = join(await getDatabasesPath(), AppConstants.databaseName);
    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      // Active les clés étrangères (désactivées par défaut dans SQLite).
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    final b = db.batch();

    b.execute('''
      CREATE TABLE neighborhoods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        is_demo INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )''');

    b.execute('''
      CREATE TABLE citizens (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        phone TEXT,
        neighborhood_id INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods (id) ON DELETE SET NULL
      )''');

    b.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT,
        icon TEXT,
        created_at TEXT NOT NULL
      )''');

    b.execute('''
      CREATE TABLE agents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        department TEXT
      )''');

    // sync_status, agent_id et is_demo sont des ajouts par rapport au cahier des charges :
    // - sync_status : local / pending_sync / synced (future version connectée)
    // - agent_id    : agent fictif affecté
    // - is_demo     : signalement fictif de démonstration
    b.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        report_number TEXT NOT NULL UNIQUE,
        citizen_id INTEGER,
        category_id INTEGER NOT NULL,
        neighborhood_id INTEGER,
        description TEXT NOT NULL,
        address_details TEXT,
        latitude REAL,
        longitude REAL,
        status TEXT NOT NULL DEFAULT 'nouveau',
        sync_status TEXT NOT NULL DEFAULT 'local',
        agent_id INTEGER,
        is_demo INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (citizen_id) REFERENCES citizens (id) ON DELETE SET NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE RESTRICT,
        FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods (id) ON DELETE SET NULL,
        FOREIGN KEY (agent_id) REFERENCES agents (id) ON DELETE SET NULL
      )''');

    b.execute('''
      CREATE TABLE report_photos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        report_id INTEGER NOT NULL,
        photo_path TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (report_id) REFERENCES reports (id) ON DELETE CASCADE
      )''');

    b.execute('''
      CREATE TABLE report_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        report_id INTEGER NOT NULL,
        previous_status TEXT,
        new_status TEXT NOT NULL,
        comment TEXT,
        changed_at TEXT NOT NULL,
        FOREIGN KEY (report_id) REFERENCES reports (id) ON DELETE CASCADE
      )''');

    b.execute('CREATE INDEX idx_reports_citizen ON reports (citizen_id)');
    b.execute('CREATE INDEX idx_reports_category ON reports (category_id)');
    b.execute('CREATE INDEX idx_reports_neighborhood ON reports (neighborhood_id)');
    b.execute('CREATE INDEX idx_reports_status ON reports (status)');
    b.execute('CREATE INDEX idx_photos_report ON report_photos (report_id)');
    b.execute('CREATE INDEX idx_history_report ON report_history (report_id)');

    await b.commit(noResult: true);

    // Données initiales (modifiables ensuite dans l'espace administration).
    final now = DateTime.now().toIso8601String();
    for (final n in DemoData.neighborhoods) {
      await db.insert('neighborhoods', {'name': n, 'is_demo': 1, 'created_at': now});
    }
    for (final c in DemoData.categories) {
      await db.insert('categories', {
        'name': c[0],
        'description': c[1],
        'icon': c[2],
        'created_at': now,
      });
    }
    for (final a in DemoData.agents) {
      await db.insert('agents', {'first_name': a[0], 'last_name': a[1], 'department': a[2]});
    }
  }
}
