import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasePath = p.join(
      await getDatabasesPath(),
      'rakyat_bersuara.db',
    );

    _database = await openDatabase(
      databasePath,
      version: 3,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            email TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            password TEXT NOT NULL,
            phone TEXT NOT NULL DEFAULT '',
            is_admin INTEGER NOT NULL DEFAULT 0,
            is_active INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE reports (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            location TEXT NOT NULL,
            reporter_name TEXT NOT NULL,
            reporter_email TEXT NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            completed_at TEXT,
            evidence_image_path TEXT,
            FOREIGN KEY (reporter_email) REFERENCES users(email)
          )
        ''');

        await db.execute('''
          CREATE TABLE report_status_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            report_id TEXT NOT NULL,
            status TEXT NOT NULL,
            changed_at TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('CREATE INDEX idx_reports_status ON reports(status)');
        await db.execute('CREATE INDEX idx_reports_created ON reports(created_at)');
        await db.execute(
          'CREATE INDEX idx_history_report ON report_status_history(report_id)',
        );

        await db.execute('''
          CREATE TABLE app_notifications (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL,
            report_id TEXT NOT NULL,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            created_at TEXT NOT NULL,
            is_read INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_notifications_user ON app_notifications(user_email, created_at)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE users ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1',
          );
          // Nonaktifkan akun warga contoh dari versi sebelumnya agar pengguna
          // wajib mendaftar, tanpa menghapus riwayat laporan yang sudah ada.
          await db.update(
            'users',
            {'is_active': 0},
            where: 'email = ? AND is_admin = 0',
            whereArgs: ['warga@rakyatbersuara.id'],
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE reports ADD COLUMN evidence_image_path TEXT',
          );
          await db.execute('''
            CREATE TABLE app_notifications (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_email TEXT NOT NULL,
              report_id TEXT NOT NULL,
              title TEXT NOT NULL,
              body TEXT NOT NULL,
              created_at TEXT NOT NULL,
              is_read INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_notifications_user ON app_notifications(user_email, created_at)',
          );
        }
      },
    );
    return _database!;
  }
}
